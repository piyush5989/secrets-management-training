-- Training-only credentials. employee_app is deliberately not a superuser.
CREATE USER employee_app WITH PASSWORD 'training-password' NOSUPERUSER NOCREATEDB NOCREATEROLE;
CREATE DATABASE employee_db OWNER employee_app;
