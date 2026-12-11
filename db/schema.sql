CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE weapon (
    weapon_id    BIGINT GENERATED ALWAYS AS IDENTITY,
    weapon_name  TEXT NOT NULL,
    category     TEXT NOT NULL,
    loadout_slot TEXT NOT NULL,
    team_side    TEXT NOT NULL
);

CREATE TABLE skin (
    skin_id      BIGINT GENERATED ALWAYS AS IDENTITY,
    weapon_id    BIGINT   NOT NULL,
    skin_name    TEXT     NOT NULL,
    rarity       TEXT     NOT NULL,
    release_year SMALLINT NOT NULL
);

CREATE TABLE marketplace (
    marketplace_id   BIGINT GENERATED ALWAYS AS IDENTITY,
    marketplace_name TEXT NOT NULL,
    venue_tier       TEXT NOT NULL
);

CREATE TABLE skin_offer (
    skin_offer_id    BIGINT GENERATED ALWAYS AS IDENTITY,
    skin_id          BIGINT         NOT NULL,
    marketplace_id   BIGINT         NOT NULL,
    full_market_name TEXT           NOT NULL,
    exterior         TEXT           NOT NULL,
    is_stattrak      BOOLEAN        NOT NULL DEFAULT FALSE,
    is_souvenir      BOOLEAN        NOT NULL DEFAULT FALSE,
    price_usd        NUMERIC(12, 2) NOT NULL
);

CREATE TABLE color (
    color_id   BIGINT GENERATED ALWAYS AS IDENTITY,
    color_name TEXT NOT NULL
);

CREATE TABLE skin_color (
    skin_id  BIGINT NOT NULL,
    color_id BIGINT NOT NULL
);

ALTER TABLE weapon
    ADD CONSTRAINT pk_weapon PRIMARY KEY (weapon_id),
    ADD CONSTRAINT uq_weapon_name UNIQUE (weapon_name),
    ADD CONSTRAINT ck_weapon_name_len CHECK (length(trim(weapon_name)) BETWEEN 1 AND 64),
    ADD CONSTRAINT ck_weapon_category CHECK (
        category IN ('rifle', 'pistol', 'smg', 'heavy', 'knife', 'gloves')
    ),
    ADD CONSTRAINT ck_weapon_team_side CHECK (team_side IN ('CT', 'T', 'Both'));

ALTER TABLE skin
    ADD CONSTRAINT pk_skin PRIMARY KEY (skin_id),
    ADD CONSTRAINT uq_skin_weapon_name UNIQUE (weapon_id, skin_name),
    ADD CONSTRAINT ck_skin_name_len CHECK (length(trim(skin_name)) BETWEEN 1 AND 100),
    ADD CONSTRAINT ck_skin_release_year CHECK (release_year BETWEEN 2013 AND 2026),
    ADD CONSTRAINT fk_skin_weapon FOREIGN KEY (weapon_id)
        REFERENCES weapon (weapon_id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE marketplace
    ADD CONSTRAINT pk_marketplace PRIMARY KEY (marketplace_id),
    ADD CONSTRAINT uq_marketplace_name UNIQUE (marketplace_name),
    ADD CONSTRAINT ck_marketplace_name_len CHECK (length(trim(marketplace_name)) BETWEEN 1 AND 48),
    ADD CONSTRAINT ck_marketplace_venue_tier CHECK (
        venue_tier IN (
            'global_p2p_orderbook',
            'cn_p2p_exchange',
            'instant_trade_store',
            'community_market'
        )
    );

ALTER TABLE skin_offer
    ADD CONSTRAINT pk_skin_offer PRIMARY KEY (skin_offer_id),
    ADD CONSTRAINT ck_skin_offer_exterior CHECK (
        exterior IN ('Factory New', 'Minimal Wear', 'Field-Tested', 'Well-Worn', 'Battle-Scarred')
    ),
    ADD CONSTRAINT ck_skin_offer_price CHECK (price_usd > 0),
    ADD CONSTRAINT ck_skin_offer_flags CHECK (NOT (is_stattrak AND is_souvenir)),
    ADD CONSTRAINT fk_skin_offer_skin FOREIGN KEY (skin_id)
        REFERENCES skin (skin_id) ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_skin_offer_marketplace FOREIGN KEY (marketplace_id)
        REFERENCES marketplace (marketplace_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT ex_skin_offer_unique_lot EXCLUDE USING gist (
        skin_id        WITH =,
        marketplace_id WITH =,
        exterior       WITH =,
        is_stattrak    WITH =,
        is_souvenir    WITH =
    );

ALTER TABLE color
    ADD CONSTRAINT pk_color PRIMARY KEY (color_id),
    ADD CONSTRAINT uq_color_name UNIQUE (color_name),
    ADD CONSTRAINT ck_color_name_len CHECK (length(trim(color_name)) BETWEEN 1 AND 32);

ALTER TABLE skin_color
    ADD CONSTRAINT pk_skin_color PRIMARY KEY (skin_id, color_id),
    ADD CONSTRAINT fk_skin_color_skin FOREIGN KEY (skin_id)
        REFERENCES skin (skin_id) ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_skin_color_color FOREIGN KEY (color_id)
        REFERENCES color (color_id) ON DELETE CASCADE ON UPDATE CASCADE;

CREATE INDEX ix_skin_weapon_rarity ON skin (weapon_id, rarity);

CREATE INDEX ix_skin_offer_skin_price ON skin_offer (skin_id, price_usd);

CREATE INDEX ix_skin_offer_market_price ON skin_offer (marketplace_id, price_usd);

CREATE INDEX ix_skin_offer_price ON skin_offer (price_usd);

CREATE INDEX ix_skin_color_color_id ON skin_color (color_id);