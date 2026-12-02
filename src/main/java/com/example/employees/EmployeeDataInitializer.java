package com.example.employees;

import java.util.List;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class EmployeeDataInitializer implements CommandLineRunner {

	private final EmployeeRepository employeeRepository;

	public EmployeeDataInitializer(EmployeeRepository employeeRepository) {
		this.employeeRepository = employeeRepository;
	}

	@Override
	public void run(String... args) {
		if (employeeRepository.count() == 0) {
			employeeRepository.saveAll(List.of(
					new Employee("Avery Chen", "Engineering"),
					new Employee("Jordan Patel", "Finance"),
					new Employee("Morgan Rivera", "Operations"),
					new Employee("Riley Thompson", "People"),
					new Employee("Casey Okafor", "Sales")));
		}
	}
}
