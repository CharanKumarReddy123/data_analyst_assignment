def minutes_to_human_readable(total_minutes: int) -> str:
    if total_minutes < 0:
        raise ValueError("Minutes cannot be negative.")
 
    hours   = total_minutes // 60   # integer division
    minutes = total_minutes % 60    # remainder
 
    if hours == 0:
        return f"{minutes} minutes"
    elif hours == 1:
        return f"{hours} hr {minutes} minutes"
    else:
        return f"{hours} hrs {minutes} minutes"
 
 
if __name__ == "__main__":
    tests = [130, 110, 60, 45, 0, 1, 59, 61, 120, 121, 180, 1440]
    print(f"{'Minutes':>8}  Result")
    print("-" * 35)
    for m in tests:
        print(f"{m:>8}  {minutes_to_human_readable(m)}")
 