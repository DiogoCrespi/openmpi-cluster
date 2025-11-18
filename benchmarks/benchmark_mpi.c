#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <mpi.h>

// Benchmark de computação científica - Versão MPI (Cluster)
// Testa performance distribuída em múltiplos nós

#define MATRIX_SIZE 1000
#define ITERATIONS 50

// Função para multiplicação de matrizes distribuída
void distributed_matrix_multiply(double *A, double *B, double *C, int size, int rank, int size_proc) {
    int rows_per_proc = size / size_proc;
    int start_row = rank * rows_per_proc;
    int end_row = (rank == size_proc - 1) ? size : (rank + 1) * rows_per_proc;
    
    // Cada processo calcula suas linhas
    for (int i = start_row; i < end_row; i++) {
        for (int j = 0; j < size; j++) {
            C[i * size + j] = 0.0;
            for (int k = 0; k < size; k++) {
                C[i * size + j] += A[i * size + k] * B[k * size + j];
            }
        }
    }
    
    // Coletar resultados de todos os processos
    MPI_Allgather(MPI_IN_PLACE, 0, MPI_DATATYPE_NULL,
                  C, rows_per_proc * size, MPI_DOUBLE, MPI_COMM_WORLD);
}

// Função para cálculo distribuído de números primos
int distributed_count_primes(int limit, int rank, int size_proc) {
    int start = (limit / size_proc) * rank + 1;
    int end = (rank == size_proc - 1) ? limit : (limit / size_proc) * (rank + 1);
    
    int local_count = 0;
    for (int i = start; i <= end; i++) {
        if (i <= 1) continue;
        int is_prime = 1;
        for (int j = 2; j * j <= i; j++) {
            if (i % j == 0) {
                is_prime = 0;
                break;
            }
        }
        if (is_prime) local_count++;
    }
    
    int total_count;
    MPI_Reduce(&local_count, &total_count, 1, MPI_INT, MPI_SUM, 0, MPI_COMM_WORLD);
    return total_count;
}

// Função para cálculo distribuído de séries matemáticas
double distributed_calculate_series(int terms, int rank, int size_proc) {
    int start = (terms / size_proc) * rank + 1;
    int end = (rank == size_proc - 1) ? terms : (terms / size_proc) * (rank + 1);
    
    double local_sum = 0.0;
    for (int i = start; i <= end; i++) {
        local_sum += 1.0 / (i * i);
    }
    
    double total_sum;
    MPI_Reduce(&local_sum, &total_sum, 1, MPI_DOUBLE, MPI_SUM, 0, MPI_COMM_WORLD);
    return total_sum;
}

int main(int argc, char *argv[]) {
    int rank, size_proc;
    double start_time, end_time;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size_proc);
    
    if (rank == 0) {
        printf("=== BENCHMARK MPI - CLUSTER OPEN MPI ===\n");
        printf("Testando performance distribuída em %d nós\n", size_proc);
        printf("Tamanho da matriz: %dx%d\n", MATRIX_SIZE, MATRIX_SIZE);
        printf("Iterações: %d\n\n", ITERATIONS);
    }
    
    // Alocar memória para matrizes
    double *A = (double*)malloc(MATRIX_SIZE * MATRIX_SIZE * sizeof(double));
    double *B = (double*)malloc(MATRIX_SIZE * MATRIX_SIZE * sizeof(double));
    double *C = (double*)malloc(MATRIX_SIZE * MATRIX_SIZE * sizeof(double));
    
    // Inicializar matrizes (apenas no processo 0)
    if (rank == 0) {
        printf("Inicializando matrizes...\n");
        srand(time(NULL));
        for (int i = 0; i < MATRIX_SIZE * MATRIX_SIZE; i++) {
            A[i] = (double)rand() / RAND_MAX;
            B[i] = (double)rand() / RAND_MAX;
        }
    }
    
    // Distribuir matrizes para todos os processos
    MPI_Bcast(A, MATRIX_SIZE * MATRIX_SIZE, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    MPI_Bcast(B, MATRIX_SIZE * MATRIX_SIZE, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    
    // Teste 1: Multiplicação de matrizes distribuída
    if (rank == 0) printf("\n1. TESTE: Multiplicação de Matrizes Distribuída\n");
    MPI_Barrier(MPI_COMM_WORLD);
    start_time = MPI_Wtime();
    
    for (int iter = 0; iter < ITERATIONS; iter++) {
        distributed_matrix_multiply(A, B, C, MATRIX_SIZE, rank, size_proc);
    }
    
    MPI_Barrier(MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        double total_time = end_time - start_time;
        printf("Tempo total: %.2f segundos\n", total_time);
        printf("Tempo por iteração: %.4f segundos\n", total_time / ITERATIONS);
        printf("Operações por segundo: %.2f MFLOPS\n", 
               (2.0 * MATRIX_SIZE * MATRIX_SIZE * MATRIX_SIZE * ITERATIONS) / (total_time * 1e6));
    }
    
    // Teste 2: Cálculo distribuído de números primos
    if (rank == 0) printf("\n2. TESTE: Cálculo Distribuído de Números Primos\n");
    int prime_limit = 100000;
    start_time = MPI_Wtime();
    int prime_count = distributed_count_primes(prime_limit, rank, size_proc);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        printf("Números primos até %d: %d\n", prime_limit, prime_count);
        printf("Tempo de execução: %.4f segundos\n", end_time - start_time);
    }
    
    // Teste 3: Cálculo distribuído de séries matemáticas
    if (rank == 0) printf("\n3. TESTE: Cálculo Distribuído de Séries Matemáticas\n");
    int series_terms = 1000000;
    start_time = MPI_Wtime();
    double series_result = distributed_calculate_series(series_terms, rank, size_proc);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        printf("Série (1/n²) com %d termos: %.10f\n", series_terms, series_result);
        printf("Tempo de execução: %.4f segundos\n", end_time - start_time);
    }
    
    // Teste 4: Operações de ponto flutuante distribuídas
    if (rank == 0) printf("\n4. TESTE: Operações de Ponto Flutuante Distribuídas\n");
    int flops_per_proc = 10000000 / size_proc;
    double local_flops_sum = 0.0;
    
    start_time = MPI_Wtime();
    for (int i = rank * flops_per_proc; i < (rank + 1) * flops_per_proc; i++) {
        local_flops_sum += sin(i) * cos(i) + sqrt(i);
    }
    
    double total_flops_sum;
    MPI_Reduce(&local_flops_sum, &total_flops_sum, 1, MPI_DOUBLE, MPI_SUM, 0, MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        printf("Resultado: %.2f\n", total_flops_sum);
        printf("Tempo de execução: %.4f segundos\n", end_time - start_time);
        printf("MFLOPS: %.2f\n", 10000000.0 / ((end_time - start_time) * 1e6));
    }
    
    // Liberar memória
    free(A);
    free(B);
    free(C);
    
    if (rank == 0) {
        printf("\n=== BENCHMARK MPI CONCLUÍDO ===\n");
    }
    
    MPI_Finalize();
    return 0;
}
