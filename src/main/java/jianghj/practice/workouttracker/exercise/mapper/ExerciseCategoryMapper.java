package jianghj.practice.workouttracker.exercise.mapper;

import jianghj.practice.workouttracker.exercise.entity.ExerciseCategory;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ExerciseCategoryMapper {
    List<ExerciseCategory> findAll();
}
