# syntax=docker/dockerfile:1.6
# Produces /out/bin/hygiene_apply and /out/bin/documentation_review.
# Requires --build-context binder-ai=../binder-ai and binder-llm=../binder-llm.

ARG CARGO_REGISTRIES_DPK_INDEX

FROM rust:1-slim-bookworm AS build
ARG CARGO_REGISTRIES_DPK_INDEX
ENV CARGO_REGISTRIES_DPK_INDEX=$CARGO_REGISTRIES_DPK_INDEX
WORKDIR /src/binder-dashboard-ops
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    git \
    libssl-dev \
    pkg-config \
  && rm -rf /var/lib/apt/lists/*
COPY .cargo/config.toml /usr/local/cargo/config.toml
COPY Cargo.toml README.md ./
COPY src ./src
COPY --from=binder-llm Cargo.toml Cargo.lock README.md build.rs LICENSE /src/binder-llm/
COPY --from=binder-llm src /src/binder-llm/src
COPY --from=binder-ai Cargo.toml Cargo.lock README.md build.rs /src/binder-ai/
RUN sed -i 's|http://127\.0\.0\.1:31127|http://host.docker.internal:31127|g' /src/binder-ai/Cargo.lock
COPY --from=binder-ai src /src/binder-ai/src
RUN cargo install --path . --bin hygiene_apply --bin documentation_review --root /out \
  && strip /out/bin/hygiene_apply /out/bin/documentation_review || true

FROM debian:bookworm-slim
COPY --from=build /out/bin/hygiene_apply /out/bin/hygiene_apply
COPY --from=build /out/bin/documentation_review /out/bin/documentation_review
