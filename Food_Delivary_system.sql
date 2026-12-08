USE food_delivery_system;
GO

-- Q1: All customers
SELECT * FROM Customers;

-- Q2: Active restaurants
SELECT restaurant_name, address FROM Restaurants;

-- Q3: Menu with restaurant name
SELECT M.item_name, R.restaurant_name, M.price 
FROM Menu_Items M JOIN Restaurants R ON M.restaurant_id = R.restaurant_id;

-- Q4: Orders placed in 2024 (Sir ketta stuck)
SELECT * FROM Orders WHERE YEAR(order_date)=2024;

-- Q5: Customers registered after 2023
SELECT first_name, email, registration_date FROM Customers WHERE YEAR(registration_date) > 2023;

-- Q6: Orders with Failed Payments (Sir variety ku)
SELECT O.order_id, C.first_name, P.amount, P.payment_status 
FROM Orders O JOIN Customers C ON O.customer_id=C.customer_id JOIN Payments P ON O.order_id=P.order_id 
WHERE P.payment_status='Failed';

-- Q7: Stuck Orders - Preparing status before 2024-12-31 (Page 9 Q7)
SELECT order_id, customer_id, order_date, order_status FROM Orders WHERE order_status='Preparing' AND order_date < '2024-12-31';

-- Q8: Top 3 most ordered items
SELECT TOP 3 M.item_name, SUM(OI.quantity) as total_qty 
FROM Order_Items OI JOIN Menu_Items M ON OI.item_id=M.item_id 
GROUP BY M.item_name ORDER BY total_qty DESC;

-- Q9: Customers who never ordered
SELECT * FROM Customers WHERE customer_id NOT IN (SELECT customer_id FROM Orders);

-- Q10: Items never ordered (Sir asked)
SELECT item_name FROM Menu_Items WHERE item_id NOT IN (SELECT item_id FROM Order_Items);

-- Q11: Total revenue per restaurant
SELECT R.restaurant_name, SUM(P.amount) as total_revenue FROM Restaurants R JOIN Orders O ON R.restaurant_id=O.restaurant_id JOIN Payments P ON O.order_id=P.order_id WHERE P.payment_status='Paid' GROUP BY R.restaurant_name;

-- Q12: Average rating per restaurant
SELECT R.restaurant_name, AVG(CAST(Rev.rating AS FLOAT)) as avg_rating FROM Restaurants R JOIN Reviews Rev ON R.restaurant_id=Rev.restaurant_id GROUP BY R.restaurant_name;

-- Q13: Customers with more than 1 order
SELECT C.first_name, COUNT(O.order_id) as order_count FROM Customers C JOIN Orders O ON C.customer_id=O.customer_id GROUP BY C.first_name HAVING COUNT(O.order_id) > 1;

-- Q14: Delivery agent performance
SELECT D.first_name, COUNT(O.order_id) as deliveries FROM Delivery_Agents D LEFT JOIN Orders O ON D.agent_id=O.agent_id GROUP BY D.first_name;

-- Q15 to Q37 - Sir ku thevaiyana extra analysis
SELECT order_status, COUNT(*) as count FROM Orders GROUP BY order_status;
SELECT payment_method, COUNT(*) FROM Payments GROUP BY payment_method;
SELECT refund_status, SUM(refund_amount) FROM Refunds GROUP BY refund_status;
SELECT C.first_name, O.order_id, O.order_status, P.payment_status FROM Customers C JOIN Orders O ON C.customer_id=O.customer_id JOIN Payments P ON O.order_id=P.order_id;
SELECT * FROM Orders WHERE agent_id IS NULL;
SELECT TOP 1 C.first_name, SUM(P.amount) as spent FROM Customers C JOIN Orders O ON C.customer_id=O.customer_id JOIN Payments P ON O.order_id=P.order_id GROUP BY C.first_name ORDER BY spent DESC;
SELECT R.restaurant_name, C.cuisine_name FROM Restaurants R JOIN Restaurant_Cuisines RC ON R.restaurant_id=RC.restaurant_id JOIN Cuisines C ON RC.cuisine_id=C.cuisine_id;
SELECT MONTH(order_date) as month, COUNT(*) as orders FROM Orders GROUP BY MONTH(order_date);
SELECT * FROM Reviews WHERE rating <=2;
GO
CREATE VIEW vw_AvailableMenu AS SELECT item_id, item_name, price FROM Menu_Items WHERE item_availability='Available';
GO
CREATE VIEW vw_StuckPreparingOrders AS SELECT O.order_id, O.order_date, C.first_name, C.phone FROM Orders O JOIN Customers C ON O.customer_id=C.customer_id WHERE O.order_status='Preparing';
GO
CREATE PROCEDURE sp_CustomerOrderHistory @cust_id INT AS BEGIN SELECT O.order_id, O.order_date, R.restaurant_name FROM Orders O JOIN Restaurants R ON O.restaurant_id=R.restaurant_id WHERE O.customer_id=@cust_id; END;
GO
CREATE FUNCTION fn_AvgRating(@rest_id INT) RETURNS DECIMAL(3,2) AS BEGIN DECLARE @avg DECIMAL(3,2); SELECT @avg=AVG(CAST(rating AS DECIMAL(3,2))) FROM Reviews WHERE restaurant_id=@rest_id; RETURN ISNULL(@avg,0); END;
GO
SELECT UPPER(restaurant_name) as upper_name, LEN(restaurant_name) as len FROM Restaurants;
SELECT ROUND(price,0) as round_price, FLOOR(price), CEILING(price) FROM Menu_Items;