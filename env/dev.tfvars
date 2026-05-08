# ============================================
# ENVIRONMENT
# ============================================
environment = "dev"

# ============================================
# LOCATION
# ============================================
location = "eastus"

# ============================================
# NETWORKING CONFIGURATION
# ============================================
vnet_address_space = ["10.0.0.0/16"]

database_subnet_prefix = ["10.0.1.0/24"]

# ============================================
# SECURITY: ALLOWED IP RANGES
# ============================================
allowed_ip_ranges = []

# ============================================
# DATABASE CONFIGURATION
# ============================================
database_name = "appdb-dev"
database_sku = "S0"
database_max_size_gb = 10

# ============================================
# BACKUP CONFIGURATION
# ============================================
backup_retention_days = 7
geo_redundant_backup_enabled = false