FROM mailhog/mailhog:v1.0.1@sha256:8d76a3d4ffa32a3661311944007a415332c4bb855657f4f6c57996405c009bea

COPY --chmod=755 commands/setup_mailhog_auth.sh /commands/setup_mailhog_auth.sh
ENTRYPOINT ["/commands/setup_mailhog_auth.sh"]
