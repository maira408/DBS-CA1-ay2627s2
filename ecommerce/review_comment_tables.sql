-- -------------------------------------------------------------
-- REVIEW
-- One review per member per product. Members may buy the same
-- product many times; they keep a single review and update it.
-- The "must have a COMPLETED order for this product" rule spans
-- other tables, so it is checked in create_review (not here).
-- -------------------------------------------------------------
CREATE TABLE public.review (
    id           SERIAL PRIMARY KEY,
    member_id    INTEGER NOT NULL,
    product_id   INTEGER NOT NULL,
    rating       INTEGER NOT NULL,
    review_text  VARCHAR(1000) NOT NULL,
    created_at   TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_review_member  FOREIGN KEY (member_id)  REFERENCES public.member(id),
    CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES public.product(id),
    CONSTRAINT uq_review_member_product UNIQUE (member_id, product_id),
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5)
);

-- -------------------------------------------------------------
-- COMMENT
-- parent_comment_id NULL  = top-level comment on the review
-- parent_comment_id set   = reply to another comment (any depth)
-- Deleting a review deletes all its comments (ON DELETE CASCADE).
-- Deleting a comment that has replies is a soft delete
-- (is_deleted = TRUE) so other members' replies are kept.
-- -------------------------------------------------------------
CREATE TABLE public.comment (
    id                 SERIAL PRIMARY KEY,
    review_id          INTEGER NOT NULL,
    member_id          INTEGER NOT NULL,
    parent_comment_id  INTEGER,
    comment_text       VARCHAR(500) NOT NULL,
    is_deleted         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_comment_review FOREIGN KEY (review_id)
        REFERENCES public.review(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_member FOREIGN KEY (member_id)
        REFERENCES public.member(id),

    -- A reply must be on the SAME review as the comment it replies to.
    -- (id, review_id) is made unique so the pair can be referenced.
    CONSTRAINT uq_comment_id_review UNIQUE (id, review_id),
    CONSTRAINT fk_comment_parent FOREIGN KEY (parent_comment_id, review_id)
        REFERENCES public.comment(id, review_id)
);

-- -------------------------------------------------------------
-- INDEXES for the common lookups
-- (review by member is already covered by uq_review_member_product)
-- -------------------------------------------------------------
CREATE INDEX idx_review_product  ON public.review(product_id);
CREATE INDEX idx_comment_review  ON public.comment(review_id);
CREATE INDEX idx_comment_parent  ON public.comment(parent_comment_id);
