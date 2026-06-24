# Note: IDE Compilation Errors

## Expected IDE Errors

You may see compilation errors in your IDE (IntelliJ, VSCode, etc.) for the database-related files before running `sbt update`. This is normal!

## Why?

The IDE cannot resolve dependencies that haven't been downloaded yet. The errors you may see:
- "Cannot resolve symbol doobie"
- "Cannot resolve symbol ContextShift"
- "Cannot resolve symbol HikariTransactor"

## Solution

Run this command to download all dependencies:

```bash
sbt update
```

Or use the setup script:

```bash
./scripts/setup-dev.sh
```

After downloading dependencies, reload your IDE project:

**IntelliJ IDEA**:
- File → Invalidate Caches / Restart
- Or: Right-click `build.sbt` → sbt → Reload sbt Project

**VS Code with Metals**:
- Command Palette → Metals: Import build

## Files That May Show Errors

These files use database libraries that need to be downloaded:
- `src/main/scala/com/example/db/DatabaseConfig.scala`
- `src/main/scala/com/example/db/UserRepository.scala`
- `src/main/scala/com/example/api/UserServiceDB.scala`
- `src/main/scala/com/example/MainDB.scala`

## Verification

After running `sbt update`, you can verify everything works:

### Option 1: Compile
```bash
sbt compile
```

### Option 2: Run
```bash
# In-memory mode (no database needed)
sbt run

# Database mode (requires PostgreSQL)
docker-compose up -d postgres
sbt "runMain com.example.MainDB"
```

### Option 3: Docker
```bash
# No compilation needed on host
./scripts/start.sh
```

## Docker Note

If you use Docker, you don't need to worry about these errors at all. The Docker image will download and compile everything automatically:

```bash
make start
# Or: ./scripts/start.sh
```

This is the easiest way to avoid any local dependency issues!

## Still Having Issues?

1. **Clean and retry**:
   ```bash
   sbt clean update compile
   ```

2. **Check SBT version**:
   ```bash
   sbt sbtVersion
   # Should show 1.9.7 or higher
   ```

3. **Check Java version**:
   ```bash
   java -version
   # Should show Java 8 or higher (11 recommended)
   ```

4. **Use Docker instead**:
   ```bash
   make start
   ```

## Summary

**IDE errors are expected initially.** Run `sbt update` to fix them, or use Docker to avoid them entirely.

