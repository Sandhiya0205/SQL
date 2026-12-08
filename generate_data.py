"""Writes data.sql with synthetic (made-up) placement data."""
import random
random.seed(42)

depts = ["CSE", "IT", "ECE", "EEE", "MECH"]
companies = [("Company A","IT Services"),("Company B","Product"),("Company C","Cloud"),
             ("Company D","Analytics"),("Company E","Core Electronics"),("Company F","IT Services"),
             ("Company G","Product"),("Company H","Cloud")]
roles = ["Software Developer", "Cloud Engineer", "Data Engineer", "Graduate Trainee"]

out = []
def insert(table, row):
    out.append(f"INSERT INTO {table} VALUES ({', '.join(repr(v) for v in row)});")

for i, d in enumerate(depts, 1):
    insert("departments", (i, d))
students = []
for i in range(1, 201):
    cgpa = round(min(9.8, max(5.5, random.gauss(7.8, 0.8))), 2)
    students.append(cgpa)
    insert("students", (i, f"Student {i:03d}", random.randint(1, 5), cgpa))
for i, c in enumerate(companies, 1):
    insert("companies", (i, *c))
drives = []
for i in range(1, 16):
    cutoff = random.choice([6.0, 6.5, 7.0, 7.5, 8.0])
    drives.append(cutoff)
    insert("drives", (i, random.randint(1, 8), random.choice(roles),
                      f"2026-{random.randint(7,11):02d}-{random.randint(1,28):02d}",
                      cutoff, random.choice([3.5, 4.5, 6.0, 7.5, 10.0, 14.0])))
app_id = 0
for drive_id, cutoff in enumerate(drives, 1):
    eligible = [s for s, g in enumerate(students, 1) if g >= cutoff]
    for s in random.sample(eligible, min(len(eligible), random.randint(30, 70))):
        app_id += 1
        status = random.choices(["Applied","Shortlisted","Interviewed","Selected","Rejected"],
                                [15, 15, 12, 10, 48])[0]
        insert("applications", (app_id, s, drive_id, status))

with open("data.sql", "w") as f:
    f.write("BEGIN;\n" + "\n".join(out) + "\nCOMMIT;\n")
