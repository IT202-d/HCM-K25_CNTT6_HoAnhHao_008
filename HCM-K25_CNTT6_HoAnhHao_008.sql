DROP DATABASE football;
CREATE DATABASE football;
USE football;

CREATE TABLE teams (
	team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    founded_year YEAR NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    ranking_position INT DEFAULT 0

);

CREATE TABLE coaches (
	coach_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    experience_years INT DEFAULT 0, 
    team_id INT,
    
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE players (
	player_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    jersey_number INT NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
    
);

CREATE TABLE matches (
	match_id INT PRIMARY KEY AUTO_INCREMENT,
    home_team_id INT,
    away_team_id INT, 
    match_date DATETIME NOT NULL,
    studium VARCHAR(100) NOT NULL,
    match_status VARCHAR(30) DEFAULT 'Scheduled',
   --  win_team_id INT,
--     FOREIGN KEY (win_team_id) REFERENCES teams(win_team_id),
    
    FOREIGN KEY (home_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (away_team_id) REFERENCES teams(team_id)
);

CREATE TABLE player_statistics (
	stat_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT,
    match_id INT,
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    yellow_carde INT DEFAULT 0,
    rating_score DECIMAL(3,1) DEFAULT 0,
    
    FOREIGN KEY (player_id) REFERENCES players(player_id),
    FOREIGN KEY (match_id) REFERENCES matches(match_id)
);

INSERT INTO teams( team_id, team_name, founded_year, stadium, ranking_position)
VALUES 
(NULL,'Manchester City', '1991', 'Etihad Stadium', 1),
(NULL,'Real Madrid', '1902', 'Santiago Bernabeu', 2),
(NULL,'Hanoi FC', '2006', 'Hang Day Stadium', 3),
(NULL,'Saigon United', '2015', 'Thong Nhat Stadium', 5),
(NULL,'Thép xanh Nam Định', '1979', 'Thiên Trường Stadium',10);

INSERT INTO coaches(coach_id , full_name, nationality, experience_years, team_id)
VALUES 
(NULL,'Pep Guardiola', 'Spanish', 15, 1),
(NULL,'Carlo Ancelotti', 'Italian', 25, 2),
(NULL,'Chu Đình Nghiêm', 'Vietnamese', 12, 3),
(NULL,'Alexandre Polking', 'German-Brazilian', 10, 4),
(NULL,'Park Hang-seo', 'Korean', 30, 5);


INSERT INTO players(player_id, full_name, jersey_number, position, salary, team_id)
VALUES 
(NULL, 'Erling Haaland', 9, 'Forward', 450000000, 1),
(NULL, 'Kevin De Bruyne', 17, 'Midfielder', 400000000, 1),
(NULL, 'Nguyễn Quang Hải', 19, 'Forward', 60000000, 3),
(NULL, 'Kylian Mbappe', 7, 'Forward', 500000000, 2),
(NULL, 'Nguyễn Văn Quyết ', 10, 'Forward', 55000000, 3);


INSERT INTO matches(match_id, home_team_id, away_team_id, match_date, studium, match_status)
VALUES 
(NULL, 1, 2, '2026-05-10 19:00', 'Etihad Stadium', 'Finished'),
(NULL, 3, 4, '2026-05-12 18:30', 'Hang Day Stadium ', 'Finished'),
(NULL, 5, 1, '2026-05-15 20:00', 'Thien Truong Stadium', 'Scheduled'),
(NULL, 2, 3, '2026-05-20 21:00', 'Santiago Bernabeu', 'Scheduled'),
(NULL, 4, 5, '2026-05-25 17:00', 'Thong Nhat Stadium', 'Scheduled');

INSERT INTO player_statistics(stat_id, player_id, match_id, goals, assists, yellow_carde, rating_score)
VALUES 
(NULL, 1, 1, 2, 1, 0, 9.5),
(NULL, 4, 1, 1, 0, 1, 8.2),
(NULL, 3, 2, 0, 2, 0, 8.5),
(NULL, 5, 2, 3, 0, 0, 9.0),
(NULL, 1, 4, 0, 0, 3, 5.0);


-- CAU 2: 
UPDATE players AS p
JOIN player_statistics AS ps
ON p.player_id = ps.player_id
SET salary = salary * 1.15
WHERE position = 'Forward'
AND rating_score > 8.0;

-- DELETE 
SET SQL_SAFE_UPDATES = 0;
DELETE FROM player_statistics 
WHERE yellow_carde > 2;


-- PHẦN 3: 
-- CÂU 1:
SELECT full_name, jersey_number, position
FROM players
WHERE salary > 50000000;


-- CÂU 2: 
SELECT team_name, stadium
FROM teams
WHERE ranking_position BETWEEN 1 AND 5
AND stadium  LIKE 'S%';

-- CÂU 3: 
SELECT match_id, studium, match_status
FROM matches
ORDER BY match_date DESC
LIMIT 3 OFFSET 3;


-- PHẦN 4: 
-- câu 1;
SELECT full_name, team_name, goals ,assists
FROM players AS p
JOIN player_statistics AS ps
ON p.player_id = ps.player_id
JOIN teams AS t
ON t.team_id = p.team_id;

-- câu 2: 
SELECT t.team_name, SUM(ps.goals) AS total_goals
FROM teams AS t
JOIN players AS p
ON t.team_id = p.team_id 
JOIN player_statistics AS ps
ON ps.player_id = p.player_id
GROUP BY t.team_name
HAVING SUM(ps.goals)  > 10;

-- câu 3: 
SELECT player_id, full_name, salary
FROM players
WHERE salary = (SELECT MAX(salary) FROM players);

-- PHẦN 5: 
-- CÂU 1: INDEX
CREATE INDEX idx_position_salary
ON players(position, salary);

-- câu 2: VIEW
CREATE VIEW view_team_name AS
SELECT team_name,
 COUNT(player_id) AS total__player,
 SUM(salary) AS total_salyry
 FROM teams AS t
 JOIN players AS p
 ON t.team_id = p.team_id
 WHERE salary <> 0
 GROUP BY team_name;
 
 -- PHẦN 6: 
 -- CÂU 1;
DELIMITER //
CREATE TRIGGER trigger_update_player_statistics
AFTER UPDATE ON player_statistics
FOR EACH ROW 
	BEGIN
		IF goals > 10 THEN
			UPDATE player_statistics
            SET salary = 
						CASE
							WHEN salary * 0.5 THEN salary = salary * 0.5
							ELSE salary = 0
                            END 
						WHERE player_id = NEW.player_id;
		END IF; 
	END //
DELIMITER ;

-- CÂU 2:
DELIMITER //
CREATE TRIGGER trigger_update_matches 
AFTER UPDATE ON matches
FOR EACH ROW
	BEGIN 
		IF NEW.match_status = 'Finished'
			UPDATE teams 
            SET ranking_position
            
    END //
DELIMITER ;
