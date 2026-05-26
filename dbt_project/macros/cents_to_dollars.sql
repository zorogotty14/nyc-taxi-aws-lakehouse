-- macros/cents_to_dollars.sql
-- Utility macro: convert an integer cent value to a dollar float.
-- Usage: {{ cents_to_dollars('amount_in_cents') }}

{% macro cents_to_dollars(column_name) %}
  ROUND({{ column_name }} / 100.0, 2)
{% endmacro %}


-- macros/safe_divide.sql (bonus macro)
-- Usage: {{ safe_divide('numerator', 'denominator') }}
{% macro safe_divide(numerator, denominator, default=0) %}
  CASE
    WHEN {{ denominator }} = 0 OR {{ denominator }} IS NULL
      THEN {{ default }}
    ELSE {{ numerator }} / {{ denominator }}
  END
{% endmacro %}
