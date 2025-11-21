CREATE TABLE product (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC,
    discount_percent INT
);

INSERT INTO product (name, price, discount_percent)
VALUES  ('Sản phẩm A (Giảm nhẹ)', 1000.00, 20),
        ('Sản phẩm B (Giảm sâu)', 2000.00, 80);

CREATE OR REPLACE PROCEDURE calculate_discount(
    p_id INT,
    OUT p_final_price NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_current_price NUMERIC;
    v_discount_percent INT;
    v_effective_discount INT;
BEGIN
    SELECT price, discount_percent
    INTO v_current_price, v_discount_percent
    FROM product
    WHERE id = p_id;
    IF NOT FOUND THEN
        RAISE NOTICE 'Không tìm thấy sản phẩm ID: %', p_id;
        p_final_price := 0;
        RETURN;
    END IF;
    IF v_discount_percent > 50 THEN
        v_effective_discount := 50;
        RAISE NOTICE 'Sản phẩm ID % có mức giảm % (>50%%), đã bị giới hạn về 50%%.', p_id, v_discount_percent;
    ELSE
        v_effective_discount := v_discount_percent;
    END IF;
    p_final_price := v_current_price - (v_current_price * v_effective_discount / 100.0);
    UPDATE product
    SET price = p_final_price
    WHERE id = p_id;

    RAISE NOTICE 'Đã cập nhật giá mới: %', p_final_price;
END;
$$;

DO $$
    DECLARE
        v_result NUMERIC;
    BEGIN
        CALL calculate_discount(1, v_result);
    END;
$$;

DO $$
    DECLARE
        v_result NUMERIC;
    BEGIN
        CALL calculate_discount(2, v_result);
    END;
$$;

SELECT * FROM product;