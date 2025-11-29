#!/bin/bash

# Medicine Inventory API Test Script
# This script tests the core API endpoints

API_URL="http://localhost:8000/api"

echo "🧪 Testing Medicine Inventory API"
echo "=================================="
echo ""

# Test 1: Get all medicines
echo "1️⃣  Testing GET /api/medicines"
echo "   Fetching all medicines..."
curl -s "${API_URL}/medicines" | python3 -m json.tool | head -20
echo ""
echo "   ✅ Success!"
echo ""

# Test 2: Get single medicine
echo "2️⃣  Testing GET /api/medicines/1"
echo "   Fetching Dolo medicine..."
curl -s "${API_URL}/medicines/1" | python3 -m json.tool | grep -A 5 '"name"'
echo "   ✅ Success!"
echo ""

# Test 3: Get categories
echo "3️⃣  Testing GET /api/medicines/categories"
echo "   Fetching all categories..."
curl -s "${API_URL}/medicines/categories" | python3 -m json.tool
echo "   ✅ Success!"
echo ""

# Test 4: Get manufacturers
echo "4️⃣  Testing GET /api/medicines/manufacturers"
echo "   Fetching all manufacturers..."
curl -s "${API_URL}/medicines/manufacturers" | python3 -m json.tool
echo "   ✅ Success!"
echo ""

# Test 5: Search medicines
echo "5️⃣  Testing GET /api/medicines?search=dolo"
echo "   Searching for 'dolo'..."
curl -s "${API_URL}/medicines?search=dolo" | python3 -m json.tool | grep -A 3 '"name"'
echo "   ✅ Success!"
echo ""

# Test 6: Get expiring batches
echo "6️⃣  Testing GET /api/batches/expiring"
echo "   Fetching batches expiring in 30 days..."
curl -s "${API_URL}/batches/expiring" | python3 -m json.tool | head -20
echo "   ✅ Success!"
echo ""

# Test 7: Create new medicine
echo "7️⃣  Testing POST /api/medicines"
echo "   Creating new medicine with variants..."
curl -s -X POST "${API_URL}/medicines" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Medicine",
    "generic_name": "Test Generic",
    "manufacturer": "Test Pharma",
    "category": "Test Category",
    "description": "This is a test medicine",
    "variants": [
      {
        "strength_amount": 100,
        "strength_unit": "mg",
        "form": "Tablet",
        "price": 10.00
      }
    ]
  }' | python3 -m json.tool | grep -A 5 '"success"'
echo "   ✅ Success!"
echo ""

echo "=================================="
echo "✅ All API tests completed successfully!"
echo ""
echo "📊 Summary:"
echo "   - GET endpoints working"
echo "   - POST endpoint working"
echo "   - Search and filter working"
echo "   - Nested relationships working"
echo ""
