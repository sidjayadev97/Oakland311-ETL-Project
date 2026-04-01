import pandas as pd
from sqlalchemy import create_engine
import requests

# this paragraph of code below handles the API call to Oakland City Data API (Socratia)
API_URL = "https://data.oaklandca.gov/resource/quth-gb8e.json"

# prints message
print("Connecting to Oakland City Data API....")
response = requests.get(API_URL)    # HTML request from Oakland API
data = response.json()    # grabs the JSON data from HTML request

# convert the json to pandas dataframe
df_311 = pd.DataFrame(data)

if 'datetimeinit' in df_311.columns:
    df_311['datetimeinit'] = pd.to_datetime(df_311['datetimeinit'])
if 'datetimeclosed' in df_311.columns:
    df_311['datetimeclosed'] = pd.to_datetime(df_311['datetimeclosed'])
df_311.columns = [c.lower() for c in df_311.columns]

column_filter = [
    'requestid',
    'datetimeinit',
    'source',
    'reqcategory',
    'description',
    'status',
    'datetimeclosed'
]

df_311 = df_311[column_filter]
df_311 = df_311.sort_values('datetimeinit',
                            ascending=False)
df_311 = df_311.drop_duplicates(subset=['requestid'])

# now let's create the database SQL-Python engine
server_name = 'localhost'
database_name = 'Oakland_311'
table_name = 'Raw_311_Data'

connection_str = (
f"mssql+pyodbc://@{server_name}/{database_name}?"
"driver=ODBC+Driver+17+for+SQL+Server&"
"Trusted_Connection=yes&"
"Encrypt=no&"
"TrustServerCertificate=yes"
)

#create engine
engine = create_engine(connection_str)
# print buffering message
print(f"Connecting to {database_name}...")

# now transfer Oakland 311 data into SQL database
df_311.to_sql(table_name, 
              engine, 
              if_exists='append',
              index=False)


engine.dispose()
print('SQL Connection closed. Database is sleeping.')