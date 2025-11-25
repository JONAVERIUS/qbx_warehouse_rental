CREATE TABLE IF NOT EXISTS `warehouse_rentals` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `citizenid` varchar(50) NOT NULL,
    `warehouse_id` varchar(50) NOT NULL,
    `stash_id` varchar(50) NOT NULL,
    `expires_at` timestamp NOT NULL DEFAULT current_timestamp(),
    PRIMARY KEY (`id`),
    UNIQUE KEY `unique_rental` (`citizenid`, `warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
