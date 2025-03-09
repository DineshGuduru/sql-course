-- Drop table customers if already exists

DROP TABLE IF EXISTS customers;

-- DDL (Data Definition Language) for the Customers table 

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'United States'
);

-- INSERT statements (Data Manipulation Language) for the Customers table

INSERT INTO Customers (customer_id, first_name, last_name, email, phone, address, city, state, zip_code, country) VALUES
(101, 'Aarav', 'Sharma', 'aarav.sharma@example.com', '91-9876543210', '101 MG Road', 'Bangalore', 'Karnataka', '560001', 'India'),
(102, 'Diya', 'Patel', 'diya.patel@example.com', '91-9988776655', '202 Linking Road', 'Mumbai', 'Maharashtra', '400001', 'India'),
(103, 'Aryan', 'Kumar', 'aryan.kumar@example.com', '91-9898989898', '303 Park Street', 'Kolkata', 'West Bengal', '700001', 'India'),
(104, 'Ishita', 'Singh', 'ishita.singh@example.com', '91-9789789789', '404 Anna Salai', 'Chennai', 'Tamil Nadu', '600001', 'India'),
(105, 'Rohan', 'Verma', 'rohan.verma@example.com', '91-9678967896', '505 Banjara Hills', 'Hyderabad', 'Telangana', '500034', 'India'),
(106, 'Ananya', 'Gupta', 'ananya.gupta@example.com', '91-9567895678', '606 Civil Lines', 'Delhi', 'Delhi', '110001', 'India'),
(107, 'Siddharth', 'Joshi', 'siddharth.joshi@example.com', '91-9456789456', '707 MG Marg', 'Pune', 'Maharashtra', '411001', 'India'),
(108, 'Neha', 'Reddy', 'neha.reddy@example.com', '91-9345679345', '808 Jubilee Hills', 'Hyderabad', 'Telangana', '500033', 'India'),
(109, 'Vikram', 'Mehta', 'vikram.mehta@example.com', '91-9234569234', '909 Mall Road', 'Lucknow', 'Uttar Pradesh', '226001', 'India'),
(110, 'Priya', 'Choudhary', 'priya.choudhary@example.com', '91-9123459123', '1010 Residency Road', 'Indore', 'Madhya Pradesh', '452001', 'India'),
(111, 'Kunal', 'Rao', 'kunal.rao@example.com', '91-9012349012', '1111 Brigade Road', 'Bangalore', 'Karnataka', '560025', 'India'),
(112, 'Shreya', 'Nair', 'shreya.nair@example.com', '91-8901238901', '1212 Marine Drive', 'Mumbai', 'Maharashtra', '400020', 'India'),
(113, 'Varun', 'Shah', 'varun.shah@example.com', '91-8790128790', '1313 Park Circus', 'Kolkata', 'West Bengal', '700017', 'India'),
(114, 'Tanvi', 'Iyer', 'tanvi.iyer@example.com', '91-8679018679', '1414 Cathedral Road', 'Chennai', 'Tamil Nadu', '600086', 'India'),
(115, 'Aditya', 'Kapoor', 'aditya.kapoor@example.com', '91-8567908567', '1515 Road No 12', 'Hyderabad', 'Telangana', '500036', 'India'),
(116, 'Simran', 'Bajwa', 'simran.bajwa@example.com', '91-8456798456', '1616 Connaught Place', 'Delhi', 'Delhi', '110002', 'India'),
(117, 'Gaurav', 'Desai', 'gaurav.desai@example.com', '91-8345678345', '1717 FC Road', 'Pune', 'Maharashtra', '411004', 'India'),
(118, 'Deepika', 'Menon', 'deepika.menon@example.com', '91-8234568234', '1818 Road No 1', 'Hyderabad', 'Telangana', '500034', 'India'),
(119, 'Manish', 'Thakur', 'manish.thakur@example.com', '91-8123458123', '1919 Hazratganj', 'Lucknow', 'Uttar Pradesh', '226001', 'India'),
(120, 'Riya', 'Soni', 'riya.soni@example.com', '91-8012348012', '2020 New Palasia', 'Indore', 'Madhya Pradesh', '452001', 'India'),
(121, 'Vedant', 'Pandey', 'vedant.pandey@example.com', '91-7901237901', '2121 Lavelle Road', 'Bangalore', 'Karnataka', '560001', 'India'),
(122, 'Aisha', 'Khan', 'aisha.khan@example.com', '91-7890127890', '2222 Bandra West', 'Mumbai', 'Maharashtra', '400050', 'India'),
(123, 'Yash', 'Agarwal', 'yash.agarwal@example.com', '91-7789017789', '2323 Sudder Street', 'Kolkata', 'West Bengal', '700016', 'India'),
(124, 'Kavya', 'Raman', 'kavya.raman@example.com', '91-7679017679', '2424 Nungambakkam', 'Chennai', 'Tamil Nadu', '600034', 'India'),
(125, 'Dhruv', 'Dubey', 'dhruv.dubey@example.com', '91-7567907567', '2525 Road No 10', 'Hyderabad', 'Telangana', '500038', 'India'),
(126, 'Sakshi', 'Rawat', 'sakshi.rawat@example.com', '91-7456797456', '2626 Karol Bagh', 'Delhi', 'Delhi', '110005', 'India'),
(127, 'Mohit', 'Sharma2', 'mohit.sharma2@example.com', '91-7345677345', '2727 Deccan Gymkhana', 'Pune', 'Maharashtra', '411004', 'India'),
(128, 'Shivani', 'Singh2', 'shivani.singh2@example.com', '91-7234567234', '2828 Road No 2', 'Hyderabad', 'Telangana', '500034', 'India'),
(129, 'Akash', 'Chauhan', 'akash.chauhan@example.com', '91-7123457123', '2929 Aminabad', 'Lucknow', 'Uttar Pradesh', '226018', 'India'),
(130, 'Sneha', 'Mishra', 'sneha.mishra@example.com', '91-7012347012', '3030 Vijay Nagar', 'Indore', 'Madhya Pradesh', '452001', 'India');
