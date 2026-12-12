class MacroIntake {
  final int calories;
  final int protein;
  final int fat;
  final int carbs;
  final int fibers;
  const MacroIntake({
    this.calories = 0,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.fibers = 0,
  });
  MacroIntake operator +(MacroIntake other){
    return MacroIntake(
      calories: calories + other.calories,
      protein: protein + other.protein,
      fat: fat + other.fat,
      carbs: carbs + other.carbs
    );
  }
  //TODO: Function that opens the camera and calculated the total nutrition from the picture.
}
