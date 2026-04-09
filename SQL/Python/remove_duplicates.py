def remove_duplicates(s: str) -> str:
    result = ""                    # start with empty string
    for char in s:                 # loop through every character
        if char not in result:     # if not already seen
            result += char         # add it
        # else: skip (duplicate)
    return result
 
 
if __name__ == "__main__":
    tests = [
        "programming",
        "hello world",
        "aabbcc",
        "abcabc",
        "PlatinumRx",
        "112233",
        "aaaa",
        "",
        "a",
    ]
    print(f"{'Input':<20}  {'Output'}")
    print("-" * 40)
    for s in tests:
        print(f"{repr(s):<20}  {repr(remove_duplicates(s))}")
 