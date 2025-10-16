from reportlab.lib.pagesizes import A4
from reportlab.lib.units import cm
from reportlab.pdfgen import canvas

# Output PDF file name
pdf_file = "cheat_sheet.pdf"

# Create a canvas object with A4 page size
c = canvas.Canvas(pdf_file, pagesize=A4)
width, height = A4

# Set a small font size (8pt)
c.setFont("Helvetica", 8)

# Start a text object at a margin from the top-left
text = c.beginText(1*cm, height - 1*cm)

# Define the cheat sheet content as a list of lines
lines = [
    "PART TWO: Fundamentals of Regression Analysis",
    "-----------------------------------------------------",
    "Chapter 4: Linear Regression with One Regressor",
    "",
    "Model:",
    "  Y = β₀ + β₁X + u",
    "",
    "OLS Estimators:",
    "  β₁̂ = Σ(Xᵢ - X̄)(Yᵢ - Ȳ) / Σ(Xᵢ - X̄)²",
    "  β₀̂ = Ȳ - β₁̂ X̄",
    "",
    "Goodness-of-Fit & Prediction:",
    "  R² = 1 - SSR/SST",
    "  SER = √(Σ(eᵢ²)/(n - 2))",
    "  Ŷ = β₀̂ + β₁̂X",
    "",
    "Key Assumptions:",
    "  1. Zero Conditional Mean: E(u|X)=0",
    "  2. i.i.d. sample",
    "  3. No perfect multicollinearity",
    "  4. Large outliers unlikely",
    "",
    "Chapter 5: Hypothesis Testing & Inference",
    "",
    "t-Statistic:",
    "  t = (β̂ - β₀) / SE(β̂)",
    "",
    "Confidence Interval:",
    "  β̂ ± t₍α/2,df₎ · SE(β̂)",
    "",
    "Hypothesis Testing:",
    "  Two-sided: H₀: βⱼ = 0 vs. Hₐ: βⱼ ≠ 0",
    "  One-sided: e.g. H₀: βⱼ ≤ 0 vs. Hₐ: βⱼ > 0",
    "",
    "Special Topics:",
    "  • Binary regressor: coefficient shows group differences.",
    "  • Heteroskedasticity: Var(u|X) ≠ constant; Homoskedasticity: Var(u|X)=σ²",
    "  • Gauss–Markov Theorem: OLS is BLUE",
    "  • Small samples: use the Student t distribution",
    "",
    "Chapter 6: Multiple Regression",
    "",
    "Model:",
    "  Y = β₀ + β₁X₁ + ... + βₖXₖ + u",
    "",
    "OLS Estimator:",
    "  β̂ = (X'X)⁻¹ X'Y",
    "",
    "Goodness-of-Fit:",
    "  R² = 1 - SSR/SST",
    "  Adjusted R² = 1 - (SSR/(n-k-1))/(SST/(n-1))",
    "",
    "Standard Error:",
    "  SE(βⱼ̂) = √(σ̂²·(X'X)⁻¹ⱼⱼ),  σ̂² = SSR/(n-k-1)",
    "",
    "Omitted Variable Bias:",
    "  Bias(β₁̂) = β_Z · Cov(X₁, Z) / Var(X₁)",
    "",
    "Key Multiple Regression Assumptions:",
    "  1. Zero conditional mean: E(u|X₁,…,Xₖ)=0",
    "  2. i.i.d. sampling",
    "  3. No perfect multicollinearity",
    "  4. Large outliers unlikely",
    "-----------------------------------------------------",
    "Keep this cheat sheet handy for quick review during your exam. Happy Studying!"
]

# Add each line to the text object
for line in lines:
    text.textLine(line)

# Draw the text object on the canvas
c.drawText(text)

# Finalize and save the PDF
c.showPage()
c.save()

print(f"PDF generated and saved as '{pdf_file}'.")
