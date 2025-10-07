#!/bin/bash

# File to store registered users and passwords
USER_FILE="./users.txt"

# Function to register a new user
register_user() {
    read -p "Enter a username: " username
    read -sp "Enter a password: " password
    echo
    read -p "Enter your phone number: " phone
    read -p "Enter your email ID: " email

    # Save user data in users.txt
    echo "$username,$password,$phone,$email" >> users.txt
    echo "User  registered successfully!"
}

# Function to login a user
login_user() {
    read -p "Enter your username: " username
    read -sp "Enter your password: " password
    echo

    # Check if the username and password match
    if grep -q "^$username,$password," users.txt; then
        echo "Login successful!"
        return 0
    else
        echo "Invalid username or password."
        return 1
    fi
}
