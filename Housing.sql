/* ================================================================
   🧹 SQL Data Cleaning 
   📂 Dataset: Nashville Housing
   👤 Author: Ahmed Mahmoud
   🗓️ Description: Cleaning and preprocessing Nashville housing data
================================================================ */

/* ---------------------------------------------------------------
   1️⃣ View all data
---------------------------------------------------------------- */
SELECT * 
FROM NashvilleHousingData.dbo.NashvilleHousing;


/* ---------------------------------------------------------------
   2️⃣ Convert SaleDate to Date format (remove time part)
---------------------------------------------------------------- */
-- Check conversion
SELECT 
    SaleDate,
    CONVERT(Date, SaleDate) AS SaleDateConverted
FROM NashvilleHousing;

-- Add new formatted column
UPDATE NashvilleHousing
SET SaleDateConverted = CONVERT(Date, SaleDate);

-- Verify update
SELECT 
    SaleDate,
    SaleDateConverted
FROM NashvilleHousing;


/* ---------------------------------------------------------------
   3️⃣ Populate missing PropertyAddress values
---------------------------------------------------------------- */
-- Check for NULL PropertyAddress
SELECT 
    ParcelID,
    PropertyAddress
FROM NashvilleHousing
WHERE PropertyAddress IS NULL
ORDER BY ParcelID;

-- Identify matching ParcelIDs with available address
SELECT 
    A.UniqueID AS A_ID,
    B.UniqueID AS B_ID,
    A.ParcelID,
    A.PropertyAddress AS A_Address,
    B.PropertyAddress AS B_Address
FROM NashvilleHousing AS A
JOIN NashvilleHousing AS B
    ON A.ParcelID = B.ParcelID  
   AND A.UniqueID <> B.UniqueID
WHERE A.PropertyAddress IS NULL;

-- Update missing PropertyAddress from duplicates
UPDATE A
SET A.PropertyAddress = ISNULL(A.PropertyAddress, B.PropertyAddress)
FROM NashvilleHousing AS A
JOIN NashvilleHousing AS B
    ON A.ParcelID = B.ParcelID
   AND A.UniqueID <> B.UniqueID
WHERE A.PropertyAddress IS NULL;


/* ---------------------------------------------------------------
   4️⃣ Split PropertyAddress into Address and City
---------------------------------------------------------------- */

SELECT 
    PropertyAddress,
    SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1) AS PropertySplitAddress,
    SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)) AS PropertyCity
FROM NashvilleHousing;

-- Add new columns
ALTER TABLE NashvilleHousing ADD PropertySplitAddress VARCHAR(255);
ALTER TABLE NashvilleHousing ADD PropertyCity VARCHAR(255);

-- Update columns
UPDATE NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1),
    PropertyCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress));


/* ---------------------------------------------------------------
   5️⃣ Split OwnerAddress into Address, City, and State
---------------------------------------------------------------- */
-- Preview split using PARSENAME
SELECT
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3) AS OwnerSplitAddress,
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2) AS OwnerCity,
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) AS OwnerState
FROM NashvilleHousing;

-- Add new columns
ALTER TABLE NashvilleHousing ADD OwnerSplitAddress VARCHAR(255);
ALTER TABLE NashvilleHousing ADD OwnerCity VARCHAR(255);
ALTER TABLE NashvilleHousing ADD OwnerState VARCHAR(255);

-- Update columns
UPDATE NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
    OwnerCity         = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
    OwnerState        = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);


/* ---------------------------------------------------------------
   6️⃣ Standardize SoldAsVacant values (Y/N → Yes/No)
---------------------------------------------------------------- */
-- Review unique values
SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM NashvilleHousing
GROUP BY SoldAsVacant;

-- Preview transformation
SELECT 
    SoldAsVacant,
    CASE 
        WHEN SoldAsVacant = 'Y' THEN 'Yes'
        WHEN SoldAsVacant = 'N' THEN 'No'
        ELSE SoldAsVacant
    END AS SoldAsVacant_Cleaned
FROM NashvilleHousing;

-- Update values
UPDATE NashvilleHousing
SET SoldAsVacant = CASE 
                       WHEN SoldAsVacant = 'Y' THEN 'Yes'
                       WHEN SoldAsVacant = 'N' THEN 'No'
                       ELSE SoldAsVacant
                   END;


/* ---------------------------------------------------------------
   7️⃣ Remove duplicate records
---------------------------------------------------------------- */
WITH CTE_Duplicates AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY 
                   ParcelID,
                   PropertyAddress,
                   SalePrice,
                   SaleDate,
                   OwnerName,
                   SoldAsVacant
               ORDER BY UniqueID
           ) AS Row_Dup
    FROM NashvilleHousing
)
-- Check duplicates
SELECT *
FROM CTE_Duplicates
WHERE Row_Dup > 1;

-- Uncomment next lines to delete duplicates
-- DELETE FROM CTE_Duplicates WHERE Row_Dup > 1;


/* ---------------------------------------------------------------
   8️⃣ Remove unused columns
---------------------------------------------------------------- */
ALTER TABLE NashvilleHousing
DROP COLUMN PropertyAddress, OwnerAddress, TaxDistrict, SaleDate;


/* ---------------------------------------------------------------
   ✅ End of Cleaning Script
---------------------------------------------------------------- */
