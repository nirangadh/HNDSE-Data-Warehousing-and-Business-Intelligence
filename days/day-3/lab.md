# Lab 3: Cleanse and integrate

You profile the enrollment extract, remove its repeated enrollments, join the admissions registry and save one conformed file, with no row invented or lost.

| | |
|---|---|
| Learning outcomes | LO2, LO3 |
| You build | component 4, Conformed enrollment file |
| Input | `enrollments_raw.csv` and `student_registry.csv`, in `days\day-3\data` |
| Today's deliverable | cleaned, integrated, transformed dataset ready to load |

## Before you start

You work in your own folder, `work\day-3`, never in `days`. A new download of the module files replaces everything in `days`, so a notebook you change there would be lost.

1. **Check your setup.** Double-click `setup\0_check_setup.bat`. *Expected:* every line says PASS, including the pandas line and the lines for `days\day-3\data\enrollments_raw.csv` and `days\day-3\data\student_registry.csv`. If a line says FAIL, do what it says, then run the check again.
2. **Make your Day 3 folder.** In File Explorer, open your kit folder, then the folder `work`. If there is no `work` folder, double-click `setup\3_start_jupyter.bat` once, then close its window: it makes `work`. Press Ctrl+Shift+N to make a new folder, type `day-3`, and press Enter. *Expected:* an empty folder, `work\day-3`.
3. **Copy the two data files.** Open `days\day-3\data`. Press Ctrl+A to select both files, then Ctrl+C to copy them. Open `work\day-3` and press Ctrl+V. Copy the files, never move them: the setup check needs the originals. *Expected:* `enrollments_raw.csv` and `student_registry.csv` in `work\day-3`, and still in `days\day-3\data`. Windows may hide the ending .csv: the files are the same.
4. **Copy the skeleton notebook.** Open `days\day-3\notebooks`. Click `d3_etl_skeleton.ipynb`, press Ctrl+C, open `work\day-3` and press Ctrl+V. Work only in this copy. Windows may hide the ending .ipynb, too. *Expected:* three files in `work\day-3`.
5. **Start Jupyter and open the notebook.** Double-click `setup\3_start_jupyter.bat`, and keep its window open. In the file list on the left of the browser, double-click `day-3`, then `d3_etl_skeleton.ipynb`. If Jupyter asks you to select a kernel, choose **Python 3 (ipykernel)**. *Expected:* the notebook opens, and the file list shows the three files.

![Where the Day 3 files go. Copy the two CSV files from days\day-3\data, and the skeleton notebook from days\day-3\notebooks, into work\day-3. The notebook saves enrollments_conformed.csv beside them, and Day 4 copies that file into its own folder.](img/files-journey.svg "Copy, never move. You work in work\day-3.")

## Objective

At the end of this lab, `work\day-3` holds `enrollments_conformed.csv`: 73 enrollments, each with its campus and programme, and no row invented or lost. Day 4 loads it into the star, so the Dean can count enrollments by campus and trust the total.

> **Quick check.** A classmate's notebook prints `78 -> 78` at step 12. Every earlier step printed what the sheet expects. What happened?
>
> - [ ] The registry join added 5 rows
> - [x] Step 5 ran again after step 8, so `df` holds the raw rows again
> - [ ] The left join should have been an inner join
>
> **Why:** Step 5 starts with `df = raw.copy()`, so running it again brings back all 78 rows. A notebook remembers what each cell did, in the order you ran them. The reset runs every cell once, in order, and puts it right.

## Steps

Every step says what to run, what you should see, and what to do if you do not see it. If you do not see the expected result, stop and fix that step before you go on.

Each step is one cell of your notebook. Copy the step's command into the empty cell below the step, then press Shift+Enter. Run each cell once, in order. [Getting started](../../getting-started.md#running-a-notebook-in-jupyterlab) shows how to run cells and save the notebook.

Some cells are written for you: the column list after step 1, and the checkpoints. Run them too, in order. A checkpoint that stops with an error means the step above it needs fixing.

> **Note.** One command puts things right, and the steps name it when you need it. The reset is **Kernel**, then **Restart Kernel and Run All Cells**, then **Restart**. It empties the notebook's memory and runs every cell once, from the top. Use it whenever a count looks wrong.

*Part 1: Cleanse*

*Exercise 1: Profile the raw file*

1. **Load both files as text, so pandas changes nothing before you have looked.** Then run the next two cells, which are written for you: one prints the column names of both files, and the other is Checkpoint 1.
   ```python
   import pandas as pd
   import numpy as np
   raw = pd.read_csv("enrollments_raw.csv", dtype=str, keep_default_na=False)
   registry = pd.read_csv("student_registry.csv", dtype=str, keep_default_na=False)
   print(raw.shape, registry.shape)
   ```
   *Expected:* `(78, 15) (22, 6)`
   *If it fails:* `No such file or directory` means the notebook is not in the folder that holds the two CSV files. Copy both files into the notebook's folder, work\day-3.
2. **Count the blanks in each column.**
   `(raw == "").sum()`
   *Expected:* Among the counts: `student_email 6`, `nationality 4`, `instructor_name 3` and `grade 18`.
   *If it fails:* `student_email 0` means you counted nulls with isnull(). The file was read as text, so a blank is an empty string: count raw == "".
3. **Look for exact copies. First compare every column, then every column except enrollment_id.**
   ```python
   print("no subset:", raw.duplicated().sum())
   print("without enrollment_id:", raw.drop(columns="enrollment_id").duplicated().sum())
   ```
   *Expected:* `no subset: 0` and `without enrollment_id: 2`. Each exact copy carries its own enrollment_id.
   *If it fails:* `not found in axis` means the column name is misspelled. The column is enrollment_id, with a double l.
4. **Turn the grain sentence into code, and count the rows that repeat an enrollment.**
   ```python
   GRAIN_COLS = ["student_id", "course_id", "semester", "academic_year"]
   print("same grain as an earlier row:", raw.duplicated(subset=GRAIN_COLS).sum())
   ```
   *Expected:* `same grain as an earlier row: 5`
   *If it fails:* `KeyError` means a column name in GRAIN_COLS does not match the file. Print raw.columns and copy the names. `NameError` means an earlier cell has not run. Run the reset: Kernel, then Restart Kernel and Run All Cells.

*Exercise 2: Standardise and deduplicate*

5. **Standardise the text columns, and map the semester spellings to two values.**
   ```python
   df = raw.copy()
   for col in ["student_email", "nationality", "instructor_name", "grade"]:
       df[col] = df[col].replace("", np.nan)
   df["student_name"] = df["student_name"].str.strip().str.title()
   df["student_email"] = df["student_email"].str.strip().str.lower()
   df["course_name"] = df["course_name"].str.strip()
   df["department"] = df["department"].str.strip().str.title()
   df["level"] = df["level"].replace({"L4": "Level 4"})
   SEM_MAP = {
       "semester 1": "Semester 1", "sem 1": "Semester 1", "s1": "Semester 1", "1": "Semester 1",
       "semester 2": "Semester 2", "sem 2": "Semester 2", "s2": "Semester 2", "2": "Semester 2",
   }
   df["semester"] = df["semester"].str.strip().str.lower().map(SEM_MAP)
   assert df["semester"].isnull().sum() == 0, "a semester spelling is missing from SEM_MAP"
   df["academic_year"] = df["academic_year"].str.replace("-", "/", regex=False)
   print(df["semester"].nunique())
   ```
   *Expected:* `2`: Semester 1 and Semester 2.
   *If it fails:* `AssertionError` means one spelling is missing from SEM_MAP. Print raw["semester"].value_counts() and add the missing spelling.
6. **Read the dates, trying each known format in turn.**
   ```python
   def parse_date(s):
       for fmt in ("%Y-%m-%d", "%d/%m/%Y", "%b %d %Y"):
           try:
               return pd.to_datetime(s, format=fmt)
           except (ValueError, TypeError):
               continue
       return pd.NaT

   df["enrollment_date"] = df["enrollment_date"].apply(parse_date)
   print("not parsed:", df["enrollment_date"].isnull().sum())
   ```
   *Expected:* `not parsed: 1`: the date 2024-02-30, which does not exist.
   *If it fails:* `doesn't match format` means you called pd.to_datetime on the whole column. The column mixes three formats: use parse_date, row by row.
7. **Repair the impossible date from its term. Semester 2 of 2023/2024 starts on 2024-02-01.**
   ```python
   df.loc[df["enrollment_date"].isnull(), "enrollment_date"] = pd.Timestamp("2024-02-01")
   print("not parsed:", df["enrollment_date"].isnull().sum())
   ```
   *Expected:* `not parsed: 0`
   *If it fails:* `DateParseError` with `must be in range` means the repair date is itself impossible. Use the term's start, 2024-02-01. `not parsed: 1` means the date went into a copy. Set it on df with df.loc, as the command does.
8. **Deduplicate on the grain, keeping the first row of each enrollment.**
   ```python
   before = len(df)
   df = df.drop_duplicates(subset=GRAIN_COLS, keep="first").reset_index(drop=True)
   print(before, "->", len(df))
   ```
   *Expected:* `78 -> 73`
   *If it fails:* `78 -> 70` means a grain column is missing from the subset, so real enrollments in different years were removed. Use all four GRAIN_COLS. `73 -> 73` means this cell ran twice. Run the reset.
9. **Sort the blank grades: allowed in the term still running, missing in a term that has ended.**
   ```python
   current_term = (df["semester"] == "Semester 2") & (df["academic_year"] == "2024/2025")
   allowed = df.loc[current_term, "grade"].isnull().sum()
   missing = df.loc[~current_term, "grade"].isnull().sum()
   df["is_graded"] = df["grade"].notnull()
   print(f"allowed blanks: {allowed}, missing: {missing}")
   ```
   *Expected:* `allowed blanks: 14, missing: 4`
   *If it fails:* `allowed blanks: 18, missing: 0` means the mask tests only the academic year. Test the semester and the academic year together.
10. **Validate grades and credits. Fix the case of b, which is a spelling problem, and flag the rest.**
    ```python
    df["grade"] = df["grade"].replace({"b": "B"})
    bad_grade = df["grade"].notnull() & ~df["grade"].isin({"A", "B", "C", "D", "F"})
    df["credits"] = pd.to_numeric(df["credits"])
    print("grade outside A to F:", bad_grade.sum())
    print("credits outside 15 or 20:", (~df["credits"].isin([15, 20])).sum())
    ```
    *Expected:* `grade outside A to F: 1` (the Z) and `credits outside 15 or 20: 2`.
    *If it fails:* `grade outside A to F: 2` means the lowercase b was not fixed first. Replace b with B, then validate. If a `ChainedAssignmentError` box appeared, you wrote inplace=True. Assign the result to df["grade"] instead. `credits outside 15 or 20: 73` means credits is still text. Run the to_numeric line.

*Part 2: Integrate and transform*

*Exercise 3: Join the registry*

11. **Standardise the registry the same way, clear its fake values, and deduplicate it on student_id.**
    ```python
    reg = registry.copy()
    reg["campus"] = reg["campus"].str.strip().str.title()
    reg["gender"] = reg["gender"].replace({"Male": "M", "Female": "F"}).replace("", np.nan)
    reg["date_of_birth"] = pd.to_datetime(reg["date_of_birth"])
    reg.loc[reg["date_of_birth"].dt.year < 1990, "date_of_birth"] = pd.NaT
    reg["entry_year"] = pd.to_numeric(reg["entry_year"])
    reg.loc[reg["entry_year"] == 0, "entry_year"] = np.nan
    reg_dedup = reg.drop_duplicates(subset="student_id", keep="first")
    print(len(reg), "->", len(reg_dedup))
    ```
    *Expected:* `22 -> 21`: student 3001's second row is gone.
    *If it fails:* `22 -> 22` means you deduplicated on every column. Student 3001's two rows differ in campus, so deduplicate on student_id.
12. **Join the registry with a left join, and count the rows before and after.**
    ```python
    merged = df.merge(reg_dedup, on="student_id", how="left")
    print(len(df), "->", len(merged))
    ```
    *Expected:* `73 -> 73`
    *If it fails:* `73 -> 62` means you wrote an inner join, which drops the 11 enrollments of students with no registry row. Use how="left". `78 -> 78` means step 5 ran again after step 8, so df holds the raw rows. Run the reset.

*Exercise 4: Derive and save*

13. **Build the derived columns, keep the 24 output columns, save the file, and read it back.**
    ```python
    final = merged.copy()
    parts = final["student_name"].str.strip().str.split(" ", n=1, expand=True)
    final["first_name"] = parts[0]
    final["last_name"] = parts[1].fillna("")
    for col in ["campus", "programme", "gender"]:
        final[col] = final[col].fillna("Unknown")
    final["age_at_enrollment"] = ((final["enrollment_date"] - final["date_of_birth"]).dt.days / 365.25).apply(
        lambda x: int(x) if pd.notnull(x) and x >= 0 else np.nan)
    final["term_label"] = final["semester"] + " " + final["academic_year"]
    final["enrollment_count"] = 1
    OUTPUT_COLS = ["enrollment_id", "student_id", "first_name", "last_name", "student_email", "nationality",
        "date_of_birth", "age_at_enrollment", "gender", "campus", "programme", "entry_year",
        "course_id", "course_name", "department", "credits", "level",
        "enrollment_date", "semester", "academic_year", "term_label",
        "grade", "is_graded", "enrollment_count"]
    final_out = final[OUTPUT_COLS]
    final_out.to_csv("enrollments_conformed.csv", index=False)
    print(pd.read_csv("enrollments_conformed.csv").shape)
    print("Unknown campus:", (final_out["campus"] == "Unknown").sum())
    ```
    *Expected:* `(73, 24)` and `Unknown campus: 11`.
    *If it fails:* `(73, 25)` means the file was written with its index. Add index=False to to_csv and save again. `Unknown campus: 0` with a `ChainedAssignmentError` box means fillna was written with inplace=True. Assign the result to final[col].

## Prove it

Run this cell after step 13. It prints the five figures of the day. Copy its output into your evidence.

```python
print("raw file:", len(raw))
print("deduplicated:", len(df))
print("join, registry not deduplicated:", len(df.merge(reg, on="student_id", how="left")))
print("inner join:", len(df.merge(reg_dedup, on="student_id", how="inner")))
print("conformed file:", final_out.shape)
```

*Expected:* `raw file: 78`, `deduplicated: 73`, `join, registry not deduplicated: 77`, `inner join: 62` and `conformed file: (73, 24)`.

Then run Checkpoint 6, below it in your notebook. It checks the same five figures.

## Break it

First, join the registry before you remove its repeated student.

```python
print(len(df.merge(reg, on="student_id", how="left")))
```

You see `77`: 4 rows invented, and no error. Count the rows before and after the join: 73 in, 77 out. Student 3001 is in the registry twice, so each of that student's 4 enrollments was copied. The fix is step 12 as written: join `reg_dedup`, which keeps 73.

Second, join with an inner join.

```python
print(len(df.merge(reg_dedup, on="student_id", how="inner")))
```

You see `62`: 11 enrollments lost, and no error. Count the rows before and after the join: 73 in, 62 out. The 3 students with no registry row are gone. The fix is `how="left"`, as step 12 writes it: those students stay, with Unknown for their campus.

Each fault only prints a count. It changes nothing in your notebook, so there is nothing to undo.

## If your result is wrong

First, run the reset: **Kernel**, then **Restart Kernel and Run All Cells**. Many wrong counts come from cells run out of order, and the reset fixes them.

If a count is still wrong, the correct output of today is in `reference/`: [enrollments_conformed.csv](reference/enrollments_conformed.csv). You may use it whenever you need to, and it costs you no marks. It means one bad result never blocks the rest of the module.

To use it, copy `days\day-3\reference\enrollments_conformed.csv` into `work\day-3`, and let it replace your own. Or copy the [solution notebook](notebooks/d3_etl_solution.ipynb) from `days\day-3\notebooks` into `work\day-3`, open it and run the reset. It writes the same file, and every output in it shows what your notebook should print.

## Today's deliverable

The plan names it: cleaned, integrated, transformed dataset ready to load.

That is one file, made by you alone: `enrollments_conformed.csv` in `work\day-3`, with 73 rows and 24 columns. Step 13 saves it, and Prove it shows its shape. Day 4 loads it into the star.

## Evidence

Keep these in folder `day-3` of your evidence repository. [Getting started](../../getting-started.md#your-evidence-repository) shows how to make it.

- `enrollments_conformed.csv`, from `work\day-3`: 73 rows and 24 columns.
- Your before-and-after counts, saved as `day-3/before-after.md`. Fill in each count from your notebook's output, in a table like the one below.
- The output of Prove it.

| Check | Before cleaning | After cleaning | Where to find it |
|---|---|---|---|
| Rows | | | step 8 |
| Repeated enrollments | | | steps 4 and 8 |
| Semester spellings | | | step 5, and its If it fails line |
| Blank grades: allowed and missing | | | steps 2 and 9 |
| Grades outside A to F | | | step 10, and its If it fails line |
| Credits outside 15 or 20 | | | step 10 |

## Thara connection

The Dean asked how many students enrolled at each campus. That count needs each enrollment once, with its campus beside it, and today's file gives exactly that. The Registrar will ask about two things. Student 3001 is in the registry at both Colombo and Kandy, and 11 enrollments have no registry row at all. Your file keeps the first campus and writes Unknown for the gaps, so neither question is hidden.
