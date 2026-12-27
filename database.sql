CREATE DATABASE RecipeRating;
GO
USE RecipeRating;
GO
CREATE TABLE [USER](
  user_id INT IDENTITY PRIMARY KEY, full_name VARCHAR(100) NOT NULL, email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL, role VARCHAR(20) NOT NULL DEFAULT 'User' CHECK (role IN ('User','Admin')),
  is_active BIT NOT NULL DEFAULT 1, created_at DATETIME NOT NULL DEFAULT GETDATE());
CREATE TABLE RECIPE(
  recipe_id INT IDENTITY PRIMARY KEY, user_id INT NOT NULL REFERENCES [USER](user_id),
  title NVARCHAR(150) NOT NULL, ingredients NVARCHAR(MAX) NOT NULL, instructions NVARCHAR(MAX) NOT NULL,
  difficulty VARCHAR(20) NOT NULL CHECK (difficulty IN ('Easy','Medium','Hard')),
  avg_rating DECIMAL(3,2) NULL, created_at DATETIME NOT NULL DEFAULT GETDATE());
CREATE TABLE REVIEW(
  review_id INT IDENTITY PRIMARY KEY, user_id INT NOT NULL REFERENCES [USER](user_id),
  recipe_id INT NOT NULL REFERENCES RECIPE(recipe_id), comment_text NVARCHAR(1000) NOT NULL,
  sentiment VARCHAR(20) NOT NULL CHECK (sentiment IN ('Positive','Neutral','Negative')),
  flag_status VARCHAR(20) NOT NULL DEFAULT 'Normal', created_at DATETIME NOT NULL DEFAULT GETDATE(),
  updated_at DATETIME NULL, CONSTRAINT UQ_Review UNIQUE(user_id, recipe_id));
GO
