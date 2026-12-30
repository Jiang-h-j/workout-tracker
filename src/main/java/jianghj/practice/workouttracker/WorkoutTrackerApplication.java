package jianghj.practice.workouttracker;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

// @SpringBootApplication是一个组合注解，包含：@SpringBootConfiguration、@EnableAutoConfiguration、@ComponentScan
@SpringBootApplication
public class WorkoutTrackerApplication {

    public static void main(String[] args) {
        SpringApplication.run(WorkoutTrackerApplication.class, args);
    }
}
