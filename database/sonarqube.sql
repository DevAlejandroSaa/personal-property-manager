-- ===================================================================
-- Script Name : sonarqube.sql
-- Service     : Sonarqube
-- Environment : Development
-- Database    : PostgreSQL 18.6
-- Author      : Alejandro Saa
-- Created On  : [2026-11-25]
-- Last Update : [2026-11-25]
-- Description :
--   Script para Sonarqube.
--
--   Este script incluye:
--     1. Creación del usuario.
--     2. Creación de la base de datos.
-- ===================================================================

-- ==========================================
-- 1. USER
-- ==========================================
CREATE USER sonar WITH ENCRYPTED PASSWORD 'sonar123';

-- ==========================================
-- 2. DATABASE
-- ==========================================
CREATE DATABASE sonarqube OWNER sonar ENCODING 'UTF8';