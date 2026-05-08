# ============================================
# ENVIRONMENT
# ============================================
environment = "prod"

# ============================================
# LOCATION
# ============================================
location = "eastus"

# ============================================
# NETWORKING CONFIGURATION
# ============================================
vnet_address_space = ["10.1.0.0/16"]

database_subnet_prefix = ["10.1.1.0/24"]

# ============================================
# SECURITY
# ============================================
allowed_ip_ranges = []


# ============================================
# DATABASE CONFIGURATION
# ============================================
database_name = "appdb-prod"
database_sku = "P2"
database_max_size_gb = 250

# ============================================
# BACKUP CONFIGURATION (CRITICAL!)
# ============================================
backup_retention_days = 35
geo_redundant_backup_enabled = true