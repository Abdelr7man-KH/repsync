import 'dart:math' as math;
enum WeightStatus{underweight, perfect, overweight, obese}

class BodyMassIndex {
  final int height;
  final double weight;
  const BodyMassIndex({
    required this.height,
    required this.weight,
  });
  double get bmiValue => weight/math.pow((height/100),2);
  WeightStatus get calculateBmi{
    if(bmiValue < 18.5){return WeightStatus.underweight;}
    else if(bmiValue <= 25){return WeightStatus.perfect;}
    else if(bmiValue <= 30){return WeightStatus.overweight;}
    else{return WeightStatus.obese;}
  }
}
