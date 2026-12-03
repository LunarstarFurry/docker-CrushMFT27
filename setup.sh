#!/usr/bin/env bash
set -e

CRUSH_MFT_BASE_DIR="/var/opt/CrushMFT27"

PUID=${PUID:-0}
PGID=${PGID:-0}

# --- 1. Execution Context Logic ---
if [ "$PUID" -ne 0 ]; then
    echo "Configured for non-root execution (UID: ${PUID}, GID: ${PGID})."

    if ! getent group crushgroup >/dev/null 2>&1; then
        groupadd -g "${PGID}" crushgroup
    fi

    if ! id -u crushuser >/dev/null 2>&1; then
        useradd -u "${PUID}" -g "${PGID}" -m -s /bin/bash crushuser
    fi

    # Fix permissions so the new user can access the folder
    chown -R "${PUID}:${PGID}" /var/opt/ /tmp/CrushMFT27.zip 2>/dev/null || true

    # Set the execution prefix
    RUN_AS="su-exec crushuser"
else
    echo "Configured for standard root execution."
    RUN_AS=""
fi

# --- 2. Extraction Logic ---
if [[ -f "${CRUSH_MFT_BASE_DIR}/CrushLauncher.jar" || -f "${CRUSH_MFT_BASE_DIR}/CrushFTP.jar" ]]; then
    echo "CrushMFT 27 already installed at ${CRUSH_MFT_BASE_DIR}. Skipping extraction."
else
    if [[ -f /tmp/CrushMFT27.zip ]]; then
        echo "Unzipping CrushMFT 27..."
        $RUN_AS unzip -o -q /tmp/CrushMFT27.zip -d /var/opt/
        rm -f /tmp/CrushMFT27.zip
    fi
fi

chmod +x "${CRUSH_MFT_BASE_DIR}/crushmft_init.sh"

# --- 3. Optional Legacy Migration Logic ---
if [[ -n "${MIGRATE_FROM:-}" && -d "${MIGRATE_FROM}" && ! -f "${CRUSH_MFT_BASE_DIR}/migration_done" ]]; then
    echo "Migrating legacy CrushFTP config from ${MIGRATE_FROM}..."
    cd "${CRUSH_MFT_BASE_DIR}" && $RUN_AS ./crushmft_init.sh jar -migrate "${MIGRATE_FROM}" --copy --no-system --needs-ok
    touch "${CRUSH_MFT_BASE_DIR}/migration_done"
    if [ "$PUID" -ne 0 ]; then
        chown "${PUID}:${PGID}" "${CRUSH_MFT_BASE_DIR}/migration_done"
    fi
fi

# --- 4. Admin Setup Logic ---
ORIGINAL_CRUSH_ADMIN_USER="${CRUSH_ADMIN_USER:-}"
ORIGINAL_CRUSH_ADMIN_PASSWORD="${CRUSH_ADMIN_PASSWORD:-}"

if [ -z "${CRUSH_ADMIN_USER:-}" ]; then
    CRUSH_ADMIN_USER=crushadmin
fi

if [ -n "${ORIGINAL_CRUSH_ADMIN_PASSWORD}" ]; then
    DISPLAYED_PASSWORD="NOT DISPLAYED!"
elif [ -f "${CRUSH_MFT_BASE_DIR}/admin_user_set" ]; then
    CRUSH_ADMIN_PASSWORD="NOT DISPLAYED!"
    DISPLAYED_PASSWORD="NOT DISPLAYED!"
elif [ -n "${ORIGINAL_CRUSH_ADMIN_USER}" ]; then
    CRUSH_ADMIN_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | fold -w 16 | head -n 1)
    DISPLAYED_PASSWORD="NOT DISPLAYED!"
else
    CRUSH_ADMIN_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | fold -w 16 | head -n 1)
    DISPLAYED_PASSWORD="${CRUSH_ADMIN_PASSWORD}"
fi

if [ -z "${CRUSH_ADMIN_PROTOCOL:-}" ]; then
    CRUSH_ADMIN_PROTOCOL=http
fi

if [ -z "${CRUSH_ADMIN_PORT:-}" ]; then
    CRUSH_ADMIN_PORT=8080
fi

# Create admin only if the admin user directory DOES NOT exist AND admin_user_set does not exist.
if [[ ! -d "${CRUSH_MFT_BASE_DIR}/users/MainUsers/${CRUSH_ADMIN_USER}" && ! -f "${CRUSH_MFT_BASE_DIR}/admin_user_set" ]]; then
    echo "Creating default admin..."
    cd "${CRUSH_MFT_BASE_DIR}" && $RUN_AS ./crushmft_init.sh jar -a "${CRUSH_ADMIN_USER}" "${CRUSH_ADMIN_PASSWORD}"
    touch "${CRUSH_MFT_BASE_DIR}/admin_user_set"

    if [ "$PUID" -ne 0 ]; then
        chown "${PUID}:${PGID}" "${CRUSH_MFT_BASE_DIR}/admin_user_set"
    fi
else
    echo "Admin user already exists or admin_user_set marker present; skipping admin creation."
fi

# --- 5. Start the Server ---
$RUN_AS "${CRUSH_MFT_BASE_DIR}/crushmft_init.sh" start

until [ -f "${CRUSH_MFT_BASE_DIR}/prefs.XML" ]; do
    sleep 1
done

echo "########################################"
echo "# User:       ${CRUSH_ADMIN_USER}"
echo "# Password:   ${DISPLAYED_PASSWORD}"
echo "########################################"

while true; do sleep 86400; done
