-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 16, 2026 at 01:24 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;


-- "university_library_management_system" database:
--------------------------------------------------------

--PROCEDURES:

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `borrow_book` (IN `p_user_id` INT, IN `p_copy_id` INT)   BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT copy_status
    INTO v_status
    FROM book_copies
    WHERE copy_id = p_copy_id;

    IF v_status = 'Available' THEN

        INSERT INTO borrowing_transactions (
            user_id,
            copy_id,
            borrow_date,
            due_date,
            transaction_status
        )
        VALUES (
            p_user_id,
            p_copy_id,
            CURRENT_DATE,
            DATE_ADD(CURRENT_DATE, INTERVAL 14 DAY),
            'Borrowed'
        );

        UPDATE book_copies
        SET copy_status = 'Borrowed'
        WHERE copy_id = p_copy_id;

    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This book copy is not available for borrowing.';
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `return_book` (IN `p_transaction_id` INT)   BEGIN
    DECLARE v_copy_id INT;

    SELECT copy_id
    INTO v_copy_id
    FROM borrowing_transactions
    WHERE transaction_id = p_transaction_id;

    UPDATE borrowing_transactions
    SET return_date = CURRENT_DATE,
        transaction_status = 'Returned'
    WHERE transaction_id = p_transaction_id;

    UPDATE book_copies
    SET copy_status = 'Available'
    WHERE copy_id = v_copy_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

-- Table structure for "authors"

CREATE TABLE `authors` (
  `author_id` int(11) NOT NULL,
  `author_name` varchar(120) NOT NULL,
  `nationality` varchar(80) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- Dumping data for table `authors`


INSERT INTO `authors` (`author_id`, `author_name`, `nationality`) VALUES
(1, 'Thomas Connolly', 'British'),
(2, 'Carolyn Begg', 'British'),
(3, 'Andrew S. Tanenbaum', 'Dutch'),
(4, 'Robert C. Martin', 'American'),
(5, 'William Stallings', 'American');

-- --------------------------------------------------------


-- Table structure for "books"

CREATE TABLE `books` (
  `book_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `isbn` varchar(20) NOT NULL,
  `publisher` varchar(120) DEFAULT NULL,
  `publication_year` year(4) DEFAULT NULL,
  `edition` varchar(50) DEFAULT NULL,
  `category_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- Dummy data for "books":

INSERT INTO `books` (`book_id`, `title`, `isbn`, `publisher`, `publication_year`, `edition`, `category_id`) VALUES
(1, 'Database Systems: A Practical Approach', '9781292061184', 'Pearson', '2015', '6th Edition', 4),
(2, 'Computer Networks', '9780132126953', 'Pearson', '2011', '5th Edition', 1),
(3, 'Clean Code', '9780132350884', 'Prentice Hall', '2008', '1st Edition', 3),
(4, 'Cryptography and Network Security', '9780134444284', 'Pearson', '2017', '7th Edition', 2),
(5, 'Introduction to Health Informatics', '9781110000001', 'Academic Press', '2020', '2nd Edition', 5);

-- --------------------------------------------------------

-- Table structure for "book_authors"

CREATE TABLE `book_authors` (
  `book_id` int(11) NOT NULL,
  `author_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- Dummy data for "book_authors"

INSERT INTO `book_authors` (`book_id`, `author_id`) VALUES
(1, 1),
(1, 2),
(2, 3),
(3, 4),
(4, 5);

-- --------------------------------------------------------

-- Table structure for "book_copies"

CREATE TABLE `book_copies` (
  `copy_id` int(11) NOT NULL,
  `book_id` int(11) NOT NULL,
  `branch_id` int(11) NOT NULL,
  `shelf_location` varchar(50) NOT NULL,
  `copy_status` enum('Available','Borrowed','Reserved','Lost','Damaged') NOT NULL DEFAULT 'Available',
  `condition_status` enum('Good','Fair','Damaged') NOT NULL DEFAULT 'Good'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for table `book_copies`

INSERT INTO `book_copies` (`copy_id`, `book_id`, `branch_id`, `shelf_location`, `copy_status`, `condition_status`) VALUES
(1, 1, 1, 'DB-A1', 'Available', 'Good'),
(2, 1, 2, 'DB-B2', 'Borrowed', 'Good'),
(3, 2, 2, 'NET-C1', 'Available', 'Good'),
(4, 3, 2, 'PROG-D1', 'Available', 'Fair'),
(5, 4, 2, 'SEC-E1', 'Borrowed', 'Good'),
(6, 5, 3, 'HEALTH-F1', 'Available', 'Good');

-- --------------------------------------------------------

-- Table structure  table "borrowing_transactions"

CREATE TABLE `borrowing_transactions` (
  `transaction_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `copy_id` int(11) NOT NULL,
  `borrow_date` date NOT NULL DEFAULT curdate(),
  `due_date` date NOT NULL,
  `return_date` date DEFAULT NULL,
  `transaction_status` enum('Borrowed','Returned','Overdue','Lost') NOT NULL DEFAULT 'Borrowed'
) ;

-- Dummy data for "borrowing_transactions"

INSERT INTO `borrowing_transactions` (`transaction_id`, `user_id`, `copy_id`, `borrow_date`, `due_date`, `return_date`, `transaction_status`) VALUES
(1, 1, 2, '2026-04-20', '2026-05-04', NULL, 'Overdue'),
(2, 2, 5, '2026-05-01', '2026-05-15', NULL, 'Borrowed'),
(3, 3, 3, '2026-04-01', '2026-04-15', '2026-04-14', 'Returned');

-- Trigger for "borrowing_transactions"

DELIMITER $$
CREATE TRIGGER `trg_create_fine_after_return` AFTER UPDATE ON `borrowing_transactions` FOR EACH ROW BEGIN
    IF NEW.return_date IS NOT NULL
       AND OLD.return_date IS NULL
       AND NEW.return_date > NEW.due_date THEN

        INSERT INTO fines (transaction_id, fine_amount, payment_status)
        VALUES (
            NEW.transaction_id,
            DATEDIFF(NEW.return_date, NEW.due_date) * 0.50,
            'Unpaid'
        );

    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

-- Table structure for "branch_libraries"

CREATE TABLE `branch_libraries` (
  `branch_id` int(11) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `campus_location` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dummy data for "branch_libraries"

INSERT INTO `branch_libraries` (`branch_id`, `branch_name`, `campus_location`) VALUES
(1, 'Main Library', 'London Campus'),
(2, 'Technology Library', 'Computing Building'),
(3, 'Health Sciences Library', 'Health Campus');

-- --------------------------------------------------------

-- Table structure for "categories"

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `parent_category_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dummy  data for "categories":

INSERT INTO `categories` (`category_id`, `category_name`, `parent_category_id`) VALUES
(1, 'Computing', NULL),
(2, 'Cyber Security', 1),
(3, 'Programming', 1),
(4, 'Databases', 1),
(5, 'Health Sciences', NULL),
(6, 'Business', NULL);

-- --------------------------------------------------------

-- Table structure for "digital_resources":

CREATE TABLE `digital_resources` (
  `resource_id` int(11) NOT NULL,
  `resource_title` varchar(200) NOT NULL,
  `resource_type` enum('E-Book','Journal','Database','Article') NOT NULL,
  `access_url` varchar(255) DEFAULT NULL,
  `max_session_minutes` int(11) NOT NULL DEFAULT 60
) ;

-- Dummy data for "digital_resources"

INSERT INTO `digital_resources` (`resource_id`, `resource_title`, `resource_type`, `access_url`, `max_session_minutes`) VALUES
(1, 'ACM Digital Library', 'Database', 'https://dl.acm.org', 90),
(2, 'Cyber Security Journal Collection', 'Journal', 'https://example.com/cyber-journals', 60),
(3, 'E-Book: SQL Fundamentals', 'E-Book', 'https://example.com/sql-ebook', 120);

-- --------------------------------------------------------

-- Table structure for "digital_resource_sessions"

CREATE TABLE `digital_resource_sessions` (
  `session_id` int(11) NOT NULL,
  `resource_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `session_start` datetime NOT NULL DEFAULT current_timestamp(),
  `session_end` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dummy data for table "digital_resource_sessions":

INSERT INTO `digital_resource_sessions` (`session_id`, `resource_id`, `user_id`, `session_start`, `session_end`) VALUES
(1, 1, 1, '2026-05-10 10:00:00', '2026-05-10 10:45:00'),
(2, 3, 2, '2026-05-11 14:00:00', NULL);

-- --------------------------------------------------------

-- Table structure for "fines"

CREATE TABLE `fines` (
  `fine_id` int(11) NOT NULL,
  `transaction_id` int(11) NOT NULL,
  `fine_amount` decimal(8,2) NOT NULL DEFAULT 0.00,
  `payment_status` enum('Unpaid','Paid','Waived') NOT NULL DEFAULT 'Unpaid',
  `payment_date` date DEFAULT NULL
) ;

-- --------------------------------------------------------

-- Table structure for "reservations"

CREATE TABLE `reservations` (
  `reservation_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `book_id` int(11) NOT NULL,
  `reservation_date` date NOT NULL DEFAULT curdate(),
  `reservation_status` enum('Active','Fulfilled','Cancelled','Expired') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dummy data for "reservations"

INSERT INTO `reservations` (`reservation_id`, `user_id`, `book_id`, `reservation_date`, `reservation_status`) VALUES
(1, 1, 4, '2026-05-10', 'Active'),
(2, 2, 1, '2026-05-11', 'Active');

-- --------------------------------------------------------

-- Table structure for "users"

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(120) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `role` enum('Student','Faculty','Staff','Admin') NOT NULL,
  `registration_date` date NOT NULL DEFAULT curdate(),
  `account_status` enum('Active','Suspended','Closed') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dummy data for "users"

INSERT INTO `users` (`user_id`, `first_name`, `last_name`, `email`, `phone_number`, `role`, `registration_date`, `account_status`) VALUES
(1, 'Kristian', 'Rossi', 'kristian.rossi@student.ac.uk', '07111111111', 'Student', '2026-05-16', 'Active'),
(2, 'Amelia', 'Brown', 'amelia.brown@student.ac.uk', '07222222222', 'Student', '2026-05-16', 'Active'),
(3, 'James', 'Wilson', 'james.wilson@northumbria.ac.uk', '07333333333', 'Faculty', '2026-05-16', 'Active'),
(4, 'Sarah', 'Taylor', 'sarah.taylor@northumbria.ac.uk', '07444444444', 'Staff', '2026-05-16', 'Active'),
(5, 'Omer', 'Raza', 'omer.raza@northumbria.ac.uk', '07555555555', 'Admin', '2026-05-16', 'Active');

-- --------------------------------------------------------

-- Structure of SQL view "view_book_catalogue"

CREATE TABLE `view_book_catalogue` (
`book_id` int(11)
,`title` varchar(200)
,`isbn` varchar(20)
,`publisher` varchar(120)
,`publication_year` year(4)
,`edition` varchar(50)
,`category_name` varchar(100)
,`authors` mediumtext
);

-- --------------------------------------------------------

-- Structure of SQL view "view_overdue_books":

CREATE TABLE `view_overdue_books` (
`transaction_id` int(11)
,`borrower` varchar(101)
,`email` varchar(120)
,`title` varchar(200)
,`borrow_date` date
,`due_date` date
,`days_overdue` int(7)
);

-- --------------------------------------------------------

-- Structure for view `view_book_catalogue`

DROP TABLE IF EXISTS `view_book_catalogue`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER 
VIEW `view_book_catalogue`  
AS SELECT `b`.`book_id` 
AS `book_id`, `b`.`title` 
AS `title`, `b`.`isbn` 
AS `isbn`, `b`.`publisher` 
AS `publisher`, `b`.`publication_year` 
AS `publication_year`, `b`.`edition` 
AS `edition`, `c`.`category_name` 
AS `category_name`, group_concat(`a`.`author_name` separator ', ') 
AS `authors` 
FROM (((`books` `b` 
join `categories` `c` on(`b`.`category_id` = `c`.`category_id`)) 
join `book_authors` `ba` on(`b`.`book_id` = `ba`.`book_id`)) 
join `authors` `a` on(`ba`.`author_id` = `a`.`author_id`)) 
GROUP BY `b`.`book_id` ;

-- --------------------------------------------------------

-- Structure for view `view_overdue_books`

DROP TABLE IF EXISTS `view_overdue_books`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` 
SQL SECURITY DEFINER 
VIEW `view_overdue_books`  
AS SELECT `bt`.`transaction_id` 
AS `transaction_id`, concat(`u`.`first_name`,' ',`u`.`last_name`) 
AS `borrower`, `u`.`email` 
AS `email`, `b`.`title` 
AS `title`, `bt`.`borrow_date` 
AS `borrow_date`, `bt`.`due_date` 
AS `due_date`, to_days(curdate()) - to_days(`bt`.`due_date`) 
AS `days_overdue` 
FROM (((`borrowing_transactions` `bt` 
join `users` `u` on(`bt`.`user_id` = `u`.`user_id`)) 
join `book_copies` `bc` on(`bt`.`copy_id` = `bc`.`copy_id`)) 
join `books` `b` on(`bc`.`book_id` = `b`.`book_id`)) 
WHERE `bt`.`due_date` < curdate() 
AND `bt`.`return_date` is null ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `authors`
--
ALTER TABLE `authors`
  ADD PRIMARY KEY (`author_id`);

--
-- Indexes for table `books`
--
ALTER TABLE `books`
  ADD PRIMARY KEY (`book_id`),
  ADD UNIQUE KEY `isbn` (`isbn`),
  ADD KEY `fk_books_category` (`category_id`),
  ADD KEY `idx_books_title` (`title`),
  ADD KEY `idx_books_isbn` (`isbn`);
ALTER TABLE `book_authors`
  ADD PRIMARY KEY (`book_id`,`author_id`),
  ADD KEY `fk_bookauthors_author` (`author_id`);

--
-- Indexes for table `book_copies`
--
ALTER TABLE `book_copies`
  ADD PRIMARY KEY (`copy_id`),
  ADD KEY `fk_copies_book` (`book_id`),
  ADD KEY `fk_copies_branch` (`branch_id`),
  ADD KEY `idx_copies_status` (`copy_status`);

--
-- Indexes for table `borrowing_transactions`
--
ALTER TABLE `borrowing_transactions`
  ADD PRIMARY KEY (`transaction_id`),
  ADD KEY `fk_transactions_user` (`user_id`),
  ADD KEY `fk_transactions_copy` (`copy_id`),
  ADD KEY `idx_transactions_due_date` (`due_date`);

--
-- Indexes for table `branch_libraries`
--
ALTER TABLE `branch_libraries`
  ADD PRIMARY KEY (`branch_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `category_name` (`category_name`),
  ADD KEY `fk_category_parent` (`parent_category_id`);

--
-- Indexes for table `digital_resources`
--
ALTER TABLE `digital_resources`
  ADD PRIMARY KEY (`resource_id`);

--
-- Indexes for table `digital_resource_sessions`
--
ALTER TABLE `digital_resource_sessions`
  ADD PRIMARY KEY (`session_id`),
  ADD KEY `fk_sessions_resource` (`resource_id`),
  ADD KEY `fk_sessions_user` (`user_id`);

--
-- Indexes for table `fines`
--
ALTER TABLE `fines`
  ADD PRIMARY KEY (`fine_id`),
  ADD UNIQUE KEY `transaction_id` (`transaction_id`);

--
-- Indexes for table `reservations`
--
ALTER TABLE `reservations`
  ADD PRIMARY KEY (`reservation_id`),
  ADD KEY `fk_reservations_user` (`user_id`),
  ADD KEY `fk_reservations_book` (`book_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_users_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `authors`
--
ALTER TABLE `authors`
  MODIFY `author_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `books`
--
ALTER TABLE `books`
  MODIFY `book_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `book_copies`
--
ALTER TABLE `book_copies`
  MODIFY `copy_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `borrowing_transactions`
--
ALTER TABLE `borrowing_transactions`
  MODIFY `transaction_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `branch_libraries`
--
ALTER TABLE `branch_libraries`
  MODIFY `branch_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `digital_resources`
--
ALTER TABLE `digital_resources`
  MODIFY `resource_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `digital_resource_sessions`
--
ALTER TABLE `digital_resource_sessions`
  MODIFY `session_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `fines`
--
ALTER TABLE `fines`
  MODIFY `fine_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reservations`
--
ALTER TABLE `reservations`
  MODIFY `reservation_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `books`
--
ALTER TABLE `books`
  ADD CONSTRAINT `fk_books_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON UPDATE CASCADE;

--
-- Constraints for table `book_authors`
--
ALTER TABLE `book_authors`
  ADD CONSTRAINT `fk_bookauthors_author` 
  FOREIGN KEY (`author_id`) 
  REFERENCES `authors` (`author_id`) 
  ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_bookauthors_book` 
  FOREIGN KEY (`book_id`) 
  REFERENCES `books` (`book_id`) 
  ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `book_copies`
--
ALTER TABLE `book_copies`
  ADD CONSTRAINT `fk_copies_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_copies_branch` FOREIGN KEY (`branch_id`) REFERENCES `branch_libraries` (`branch_id`) ON UPDATE CASCADE;

--
-- Constraints for table `borrowing_transactions`
--
ALTER TABLE `borrowing_transactions`
  ADD CONSTRAINT `fk_transactions_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_transactions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE;

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `fk_category_parent` FOREIGN KEY (`parent_category_id`) REFERENCES `categories` (`category_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `digital_resource_sessions`
--
ALTER TABLE `digital_resource_sessions`
  ADD CONSTRAINT `fk_sessions_resource` FOREIGN KEY (`resource_id`) REFERENCES `digital_resources` (`resource_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `fines`
--
ALTER TABLE `fines`
  ADD CONSTRAINT `fk_fines_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `borrowing_transactions` (`transaction_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `reservations`
--
ALTER TABLE `reservations`
  ADD CONSTRAINT `fk_reservations_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservations_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
