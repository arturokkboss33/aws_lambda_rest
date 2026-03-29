FROM ghcr.io/astral-sh/uv:0.9.2 AS uv

FROM public.ecr.aws/lambda/python:3.13 AS builder

# Enable bytecode compilation for faster cold starts.
ENV UV_COMPILE_BYTECODE=1

# Disable installer metadata for deterministic layers.
ENV UV_NO_INSTALLER_METADATA=1

# Enable copy mode to support bind mount caching.
ENV UV_LINK_MODE=copy

RUN --mount=from=uv,source=/uv,target=/bin/uv \
    --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv export --frozen --no-emit-workspace --no-dev --no-editable -o requirements.txt && \
    uv pip install -r requirements.txt --target "${LAMBDA_TASK_ROOT}"

FROM public.ecr.aws/lambda/python:3.13

COPY --from=builder ${LAMBDA_TASK_ROOT} ${LAMBDA_TASK_ROOT}

COPY ./src/lambda_rest ${LAMBDA_TASK_ROOT}/lambda_rest

CMD ["lambda_rest.lambda_function.lambda_handler"]
