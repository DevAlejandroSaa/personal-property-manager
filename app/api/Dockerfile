# ─── DEVELOPMENT ───────────────────────────────
FROM maven:3-eclipse-temurin-27

WORKDIR /api

# EXPOSE 8081

RUN printf '%s\n' \
  '#!/bin/sh' \
  'cd /api' \
  'snapshot() {' \
  '  find /api/src /api/pom.xml -type f \( -name "*.java" -o -name "*.yml" -o -name "*.yaml" -o -name "*.properties" -o -name "*.xml" \) -exec stat -c "%n:%y:%s" {} + 2>/dev/null | sort | cksum' \
  '}' \
  'pom_snapshot() {' \
  '  stat -c "%n:%y:%s" /api/pom.xml 2>/dev/null | cksum' \
  '}' \
  'APP_PID=""' \
  'stop_app() {' \
  '  if [ -n "$APP_PID" ] && kill -0 "$APP_PID" 2>/dev/null; then' \
  '    kill "$APP_PID" 2>/dev/null || true' \
  '    wait "$APP_PID" 2>/dev/null || true' \
  '  fi' \
  '  APP_PID=""' \
  '}' \
  'trap stop_app EXIT INT TERM' \
  'start_app() {' \
  '  echo "[ppm-backend] Compilando e iniciando API..."' \
  '  mvn compile -DskipTests || return 1' \
  '  touch /api/target/classes/.reloadtrigger' \
  '  mvn spring-boot:run -Dspring-boot.run.jvmArguments="-Dspring.devtools.restart.trigger-file=.reloadtrigger" &' \
  '  APP_PID=$!' \
  '}' \
  'LAST="$(snapshot)"' \
  'LAST_POM="$(pom_snapshot)"' \
  'start_app || true' \
  'while true; do' \
  '  sleep 1' \
  '  CURR="$(snapshot)"' \
  '  if [ "$CURR" != "$LAST" ]; then' \
  '    LAST="$CURR"' \
  '    CURR_POM="$(pom_snapshot)"' \
  '    if [ "$CURR_POM" != "$LAST_POM" ]; then' \
  '      LAST_POM="$CURR_POM"' \
  '      echo "[ppm-backend] Cambio en pom.xml, reiniciando API..."' \
  '      stop_app' \
  '      start_app || true' \
  '    elif [ -n "$APP_PID" ] && kill -0 "$APP_PID" 2>/dev/null; then' \
  '      echo "[ppm-backend] Cambio detectado, recompilando..."' \
  '      if mvn compile -DskipTests; then' \
  '        touch /api/target/classes/.reloadtrigger' \
  '        echo "[ppm-backend] Reinicio disparado en DevTools"' \
  '      else' \
  '        echo "[ppm-backend] Error de compilacion, esperando guardado..."' \
  '      fi' \
  '    else' \
  '      echo "[ppm-backend] Cambio detectado, reintentando arranque..."' \
  '      start_app || true' \
  '    fi' \
  '  fi' \
  'done' \
  > /usr/local/bin/dev && chmod +x /usr/local/bin/dev

EXPOSE 8081

CMD ["/usr/local/bin/dev"]
