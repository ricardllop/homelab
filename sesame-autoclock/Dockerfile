FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers

WORKDIR /opt/app

# office route (Sesame._office_route): Cisco VPN client; app/vpn-route.sh
# sets up the split-tunnel route with `ip`
RUN apt-get update \
    && apt-get install -y --no-install-recommends openconnect iproute2 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && playwright install --with-deps chromium

COPY app/ ./app/

CMD ["python", "-m", "app.main"]
