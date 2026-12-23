
<%@ page import="java.net.*" %>
<%@ page import="java.net.http.*" %>
<%@ page import="org.json.*" %>

<html>
<head>
    <title>Bitcoin App</title>

    <style>
        * {
            font-size: 40px;
            text-align: center;
        }

        body {
            background-color: lightpink;
        }
    </style>
</head>

<body>

    <h1>Bitcoin App</h1>

    <form method="POST">

        <input type="number"
               step="0.01"
               min="0.01"
               name="amt"
               placeholder="Enter number of coins"
               required
        />

        <br/><br/>

        <input type="radio"
               name="currency"
               value="inr"
               checked
        /> INR

        <input type="radio"
               name="currency"
               value="usd"
        /> USD

        <br/><br/>

        <input type="submit"
               value="Calculate"
               name="btn"
        />

    </form>

    <%
        if (request.getParameter("btn") != null)
        {
            try
            {
                double amt = Double.parseDouble(
                    request.getParameter("amt")
                );

                String currency =
                    request.getParameter("currency");

                if (!currency.equals("inr") &&
                    !currency.equals("usd"))
                {
                    throw new Exception("Invalid currency");
                }

                String apiUrl =
                    "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies="
                    + currency;

                HttpClient client = HttpClient.newHttpClient();

                HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(apiUrl))
                    .GET()
                    .build();

                HttpResponse<String> res =
                    client.send(
                        req,
                        HttpResponse.BodyHandlers.ofString()
                    );

                if (res.statusCode() != 200)
                {
                    out.println("API Error: " + res.statusCode());
                }
                else
                {
                    String jsonData = res.body();

                    JSONObject jo = new JSONObject(jsonData);

                    JSONObject bitcoin =
                        jo.getJSONObject("bitcoin");

                    double RATE = 0;

                    java.util.Iterator<String> keys =
                        bitcoin.keys();

                    while (keys.hasNext())
                    {
                        String key = keys.next();

                        if (key.equalsIgnoreCase(currency))
                        {
                            RATE = bitcoin.getDouble(key);
                            break;
                        }
                    }

                    if (RATE == 0)
                    {
                        out.println("Currency rate not found");
                    }
                    else
                    {
                        double famt = amt * RATE;

                        if (currency.equals("inr"))
                        {
                            out.println(
                                "&#8377;" +
                                String.format("%.2f", famt)
                            );
                        }
                        else
                        {
                            out.println(
                                "$" +
                                String.format("%.2f", famt)
                            );
                        }
                    }
                }
            }
            catch(NumberFormatException e)
            {
                out.println("Amount should be in numbers only");
            }
            catch(Exception e)
            {
                out.println("Issue: " + e.getMessage());
            }
        }
    %>

</body>
</html>
