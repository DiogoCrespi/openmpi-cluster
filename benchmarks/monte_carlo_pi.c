#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <mpi.h>
#include <time.h>

// Simulação de Monte Carlo para cálculo de π
// Algoritmo: Gerar pontos aleatórios em um quadrado e contar quantos estão dentro do círculo

#define MAX_ITERATIONS 100000000  // 100 milhões de iterações

// Função para gerar número aleatório entre 0 e 1
double random_double() {
    return (double)rand() / RAND_MAX;
}

// Função para calcular π usando Monte Carlo
double monte_carlo_pi(long long iterations, int rank) {
    long long points_in_circle = 0;
    
    // Usar seed diferente para cada processo
    srand(time(NULL) + rank);
    
    for (long long i = 0; i < iterations; i++) {
        double x = random_double();
        double y = random_double();
        
        // Verificar se o ponto está dentro do círculo (raio = 1)
        if (x * x + y * y <= 1.0) {
            points_in_circle++;
        }
    }
    
    // π ≈ 4 * (pontos no círculo / total de pontos)
    return 4.0 * (double)points_in_circle / (double)iterations;
}

// Função para calcular erro relativo
double calculate_error(double estimated_pi, double actual_pi) {
    return fabs(estimated_pi - actual_pi) / actual_pi * 100.0;
}

// Função para estimar tempo de convergência
long long estimate_convergence_iterations(double target_error, int rank) {
    long long iterations = 1000;
    double current_error = 100.0;
    const double actual_pi = 3.14159265358979323846;
    
    srand(time(NULL) + rank);
    
    while (current_error > target_error && iterations < MAX_ITERATIONS) {
        double estimated_pi = monte_carlo_pi(iterations, rank);
        current_error = calculate_error(estimated_pi, actual_pi);
        iterations *= 2;
    }
    
    return iterations;
}

int main(int argc, char *argv[]) {
    int rank, size;
    double start_time, end_time;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    // Número de iterações (pode ser passado como argumento)
    long long total_iterations = 10000000;  // 10 milhões
    if (argc > 1) {
        total_iterations = atoll(argv[1]);
        if (total_iterations > MAX_ITERATIONS) {
            total_iterations = MAX_ITERATIONS;
        }
    }
    
    if (rank == 0) {
        printf("==========================================\n");
        printf("    MONTE CARLO - CÁLCULO DE π\n");
        printf("==========================================\n");
        printf("Total de iterações: %lld\n", total_iterations);
        printf("Número de processos: %d\n", size);
        printf("Algoritmo: Simulação de Monte Carlo\n");
        printf("==========================================\n\n");
    }
    
    // Dividir iterações entre processos
    long long iterations_per_proc = total_iterations / size;
    long long remaining_iterations = total_iterations % size;
    
    // Distribuir iterações extras
    if (rank < remaining_iterations) {
        iterations_per_proc++;
    }
    
    if (rank == 0) {
        printf("Iterações por processo: %lld\n", iterations_per_proc);
        printf("Iniciando simulação...\n");
    }
    
    // Medir tempo de execução
    MPI_Barrier(MPI_COMM_WORLD);
    start_time = MPI_Wtime();
    
    // Executar Monte Carlo
    double local_pi = monte_carlo_pi(iterations_per_proc, rank);
    
    // Coletar resultados de todos os processos
    double *all_pi_values = NULL;
    if (rank == 0) {
        all_pi_values = malloc(size * sizeof(double));
    }
    
    MPI_Gather(&local_pi, 1, MPI_DOUBLE, all_pi_values, 1, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    
    MPI_Barrier(MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        double total_time = end_time - start_time;
        
        // Calcular média ponderada
        double weighted_pi = 0.0;
        for (int i = 0; i < size; i++) {
            weighted_pi += all_pi_values[i];
        }
        weighted_pi /= size;
        
        const double actual_pi = 3.14159265358979323846;
        double error = calculate_error(weighted_pi, actual_pi);
        
        printf("\n==========================================\n");
        printf("    RESULTADOS MONTE CARLO\n");
        printf("==========================================\n");
        printf("π estimado: %.10f\n", weighted_pi);
        printf("π real:     %.10f\n", actual_pi);
        printf("Erro:       %.6f%%\n", error);
        printf("Tempo de execução: %.4f segundos\n", total_time);
        printf("Iterações por segundo: %.2e\n", (double)total_iterations / total_time);
        printf("==========================================\n");
        
        // Mostrar resultados por processo
        printf("Resultados por processo:\n");
        for (int i = 0; i < size; i++) {
            double proc_error = calculate_error(all_pi_values[i], actual_pi);
            printf("Processo %d: π = %.10f (erro: %.6f%%)\n", 
                   i, all_pi_values[i], proc_error);
        }
        
        // Análise de convergência
        printf("\nAnálise de Convergência:\n");
        printf("- Erro atual: %.6f%%\n", error);
        if (error < 0.1) {
            printf("- Convergência: EXCELENTE\n");
        } else if (error < 1.0) {
            printf("- Convergência: BOA\n");
        } else if (error < 5.0) {
            printf("- Convergência: MODERADA\n");
        } else {
            printf("- Convergência: BAIXA\n");
        }
        
        // Estimar iterações necessárias para melhor precisão
        printf("\nEstimativas para melhor precisão:\n");
        printf("- Para erro < 0.1%%: ~%.0e iterações\n", 
               (double)total_iterations * (error / 0.1) * (error / 0.1));
        printf("- Para erro < 0.01%%: ~%.0e iterações\n", 
               (double)total_iterations * (error / 0.01) * (error / 0.01));
        
        // Classificação de performance
        double iterations_per_sec = (double)total_iterations / total_time;
        if (iterations_per_sec > 1e8) {
            printf("Classificação: ALTA PERFORMANCE\n");
        } else if (iterations_per_sec > 1e7) {
            printf("Classificação: PERFORMANCE MODERADA\n");
        } else {
            printf("Classificação: PERFORMANCE BÁSICA\n");
        }
        printf("==========================================\n");
        
        free(all_pi_values);
    }
    
    MPI_Finalize();
    return 0;
}
