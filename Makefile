DB_NAME = a.tyts
DUMP_FILE = a.tyts.sql
EXEC = docker compose exec -T db

.PHONY: db dump check down

db:
	docker compose up -d --wait
	$(EXEC) psql -U postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS \"$(DB_NAME)\";"
	$(EXEC) psql -U postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE \"$(DB_NAME)\" ENCODING 'UTF8' TEMPLATE template0;"
	$(EXEC) psql -U postgres -d "$(DB_NAME)" -v ON_ERROR_STOP=1 < db/schema.sql
	$(EXEC) psql -U postgres -d "$(DB_NAME)" -v ON_ERROR_STOP=1 < db/seed.sql

dump:
	$(EXEC) pg_dump -U postgres --no-owner --no-privileges --clean --if-exists --create -d "$(DB_NAME)" > $(DUMP_FILE)

check:
	$(EXEC) psql -U postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS \"$(DB_NAME)\";"
	$(EXEC) psql -U postgres -v ON_ERROR_STOP=1 -d postgres < $(DUMP_FILE)
	$(EXEC) psql -U postgres -d "$(DB_NAME)" -c "\dt"

down:
	docker compose down -v