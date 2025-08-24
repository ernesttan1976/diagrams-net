-- Initialize diagrams database
CREATE DATABASE IF NOT EXISTS diagrams;

-- Create tables for diagram storage
CREATE TABLE IF NOT EXISTS diagrams (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index for faster searches
CREATE INDEX IF NOT EXISTS idx_diagrams_name ON diagrams(name);
CREATE INDEX IF NOT EXISTS idx_diagrams_created_at ON diagrams(created_at);
