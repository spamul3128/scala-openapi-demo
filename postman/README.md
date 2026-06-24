# Postman Collections and Usage Guide

## Overview

This directory contains Postman collections for testing the User Management API.

## Files

### 1. User-Management-API.postman_collection.json

This is the main collection that includes:
- **All API endpoints** (GET, POST, PUT, DELETE)
- **Automated tests** for each endpoint
- **Test data** and example requests
- **Bulk test data creation** for seeding

### 2. User-Management-API-Environment.postman_environment.json

Environment configuration with variables for different deployment environments:
- Local development (`http://localhost:8080`)
- Docker deployment
- Production

## Importing into Postman

### Method 1: Import from Files

1. Open Postman
2. Click "Import" button (top left)
3. Drag and drop both JSON files, or click "Choose Files" and select them
4. Click "Import"

### Method 2: Import from URL

If these files are in a Git repository:

1. Click "Import" in Postman
2. Select "Link" tab
3. Paste the raw URL to the collection file
4. Click "Continue" and then "Import"

## Using the Collection

### 1. Select Environment

1. Click the environment dropdown (top right)
2. Select "User Management API - Local"

### 2. Run Individual Requests

- Expand the "Users" folder
- Click any request to open it
- Click "Send" to execute
- View the response and test results in the tabs below

### 3. Run Entire Collection

1. Click "..." next to the collection name
2. Select "Run collection"
3. Select which requests to run
4. Click "Run User Management API"
5. View detailed test results

### 4. Seed Test Data

The "Bulk Test Data" folder contains requests to create multiple test users:

1. Expand "Bulk Test Data" folder
2. Click "Run" on the folder (or run collection)
3. All test users will be created

## Available Requests

### User Operations

1. **List All Users** - `GET /users`
   - Returns all users in the system
   - Tests: Status 200, array response, response time

2. **Get User By ID** - `GET /users/{id}`
   - Returns specific user
   - Tests: Status 200, correct structure, ID matches

3. **Create User** - `POST /users`
   - Creates new user with name, email, and optional age
   - Tests: Status 201, correct data returned

4. **Create User - No Age** - `POST /users`
   - Creates user without age (demonstrates optional field)
   - Tests: Status 201, user created

5. **Update User** - `PUT /users/{id}`
   - Updates existing user
   - Tests: Status 200, data updated correctly

6. **Delete User** - `DELETE /users/{id}`
   - Deletes user by ID
   - Tests: Status 204, empty response

7. **Get Non-Existent User** - `GET /users/99999`
   - Tests error handling
   - Tests: Status 404, error structure

### Bulk Test Data

Pre-configured requests to create test users:
- Sarah Connor (age 35)
- John Connor (age 28)
- Kyle Reese (age 32)
- T-800 Terminator (no age)
- Miles Dyson (age 45)

## Test Scenarios

### Success Path Testing

1. Run "List All Users" to see initial data
2. Run "Create User" to add a new user
3. Run "Get User By ID" to verify creation
4. Run "Update User" to modify data
5. Run "List All Users" to see updated data
6. Run "Delete User" to remove a user
7. Run "List All Users" to confirm deletion

### Error Testing

1. Run "Get Non-Existent User" (404 error)
2. Try creating user with duplicate email (400 error)
3. Try updating non-existent user (404 error)
4. Try deleting non-existent user (404 error)

## Automated Tests

Each request includes automated tests that check:

- **HTTP Status Codes**: Verify correct response codes
- **Response Structure**: Validate JSON structure
- **Data Validation**: Ensure returned data matches expectations
- **Response Time**: Check performance (< 500ms)
- **Error Handling**: Validate error responses

### Test Results

After running a request:
- Green checkmarks (✓) indicate passing tests
- Red X marks indicate failures
- View detailed results in the "Test Results" tab

## Environment Variables

The collection uses these variables:

- `baseUrl`: API base URL (default: `http://localhost:8080`)
- `createdUserId`: Dynamically set after creating a user (used for subsequent tests)

### Switching Environments

To test against different environments:

1. Update environment variables
2. Or create new environment with different values
3. Select appropriate environment before running tests

## CI/CD Integration

### Newman (Postman CLI)

Run tests from command line:

```bash
# Install Newman
npm install -g newman

# Run collection
newman run User-Management-API.postman_collection.json \
  -e User-Management-API-Environment.postman_environment.json

# With HTML report
newman run User-Management-API.postman_collection.json \
  -e User-Management-API-Environment.postman_environment.json \
  --reporters cli,html \
  --reporter-html-export report.html
```

### Integration with CI/CD

Add to your CI/CD pipeline (e.g., GitHub Actions):

```yaml
- name: Run API Tests
  run: |
    npm install -g newman
    newman run postman/User-Management-API.postman_collection.json \
      -e postman/User-Management-API-Environment.postman_environment.json \
      --reporters cli,json \
      --reporter-json-export test-results.json
```

## Tips and Best Practices

1. **Use Variables**: Utilize collection/environment variables for reusable values
2. **Chain Requests**: Use test scripts to save IDs and use in subsequent requests
3. **Organize Tests**: Group related requests in folders
4. **Document Requests**: Add descriptions to explain what each request does
5. **Version Control**: Keep collections in Git for team collaboration
6. **Regular Updates**: Update tests when API changes

## Troubleshooting

### Common Issues

1. **Connection Refused**
   - Ensure API is running: `./scripts/start.sh` or `sbt run`
   - Check baseUrl in environment matches your setup

2. **404 Errors**
   - Verify API is running on correct port
   - Check endpoint paths are correct

3. **Tests Failing**
   - Check response structure matches expected format
   - Verify test data is available
   - Clear database and re-seed if needed

4. **Timeout Errors**
   - Increase timeout in Postman settings
   - Check if API/database is slow or unresponsive

## Support

For issues or questions:
- Check API documentation: http://localhost:8080/docs
- Review test scripts in collection
- Check server logs: `./scripts/logs.sh`

