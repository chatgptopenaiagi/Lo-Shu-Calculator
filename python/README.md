# Lo Shu Calculator for Python

Install the wheel with `python -m pip install lo_shu_calculator-1.0.0-py3-none-any.whl`.
The runtime needs only Python 3.10 or later. Run `lo-shu verify` for arithmetic checks.

```python
from datetime import date
from lo_shu_calculator import calculate, calculate_year, get_profile

print(calculate(date(1990, 6, 15)))  # 1
print(calculate_year("-100000000000000000000000000000000000000000"))
print(get_profile(8, language="ro")["name"])
```

Dates use a proleptic Gregorian calendar in years 1–9999, with a fixed February 4
boundary. For signed mathematical years use ASCII decimal strings or Python integers.
No astronomical correction is applied. The cultural profiles are reflection prompts.
They have no established predictive power.

See the [API and CLI guide](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/docs/PYTHON.md).
