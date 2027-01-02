package jianghj.practice.workouttracker.exercise.mapper;

import jianghj.practice.workouttracker.exercise.entity.ExerciseCategory;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;

@SpringBootTest
public class ExerciseCategoryMapperTest {

    @Autowired
    private ExerciseCategoryMapper exerciseCategoryMapper;

    @Test
    void shouldFindAllExerciseCategories() {
        List<ExerciseCategory> exerciseCategories = exerciseCategoryMapper.findAll();
        assertNotNull(exerciseCategories);
        assertFalse(exerciseCategories.isEmpty());

        for (ExerciseCategory exerciseCategory : exerciseCategories) {
            assertNotNull(exerciseCategory.getId());
            assertNotNull(exerciseCategory.getName());
            System.out.println(exerciseCategory.getId() + ":" + exerciseCategory.getName());
        }
    }

}
