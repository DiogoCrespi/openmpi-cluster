#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <omp.h>

// Benchmark de computação científica - Versão Standalone
// Testa performance de operações matemáticas intensivas

#define MATRIX_SIZE 1000
#define ITERATIONS 100

// Função para multiplicação de matrizes
void matrix_multiply(double **A, double **B, double **C, int size) {
    #pragma omp parallel for
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            C[i][j] = 0.0;
            for (int k = 0; k < size; k++) {
                C[i][j] += A[i][k] * B[k][j];
            }
        }
    }
}

// Função para cálculo de números primos
int count_primes(int limit) {
    int count = 0;
    #pragma omp parallel for reduction(+:count)
    for (int i = 2; i <= limit; i++) {
        int is_prime = 1;
        for (int j = 2; j * j <= i; j++) {
            if (i % j == 0) {
                is_prime = 0;
                break;
            }
        }
        if (is_prime) count++;
    }
    return count;
}

// Função para cálculo de séries matemáticas
double calculate_series(int terms) {
    double sum = 0.0;
    #pragma omp parallel for reduction(+:sum)
    for (int i = 1; i <= terms; i++) {
        sum += 1.0 / (i * i);
    }
    return sum;
}

int main() {
    printf("=== BENCHMARK STANDALONE - CLUSTER OPEN MPI ===\n");
    printf("Testando performance em container único\n\n");
    
    // Informações do sistema
    int num_threads = omp_get_max_threads();
    printf("Threads disponíveis: %d\n", num_threads);
    printf("Tamanho da matriz: %dx%d\n", MATRIX_SIZE, MATRIX_SIZE);
    printf("Iterações: %d\n\n", ITERATIONS);
    
    clock_t start, end;
    double cpu_time_used;
    
    // Alocar memória para matrizes
    double **A = (double**)malloc(MATRIX_SIZE * sizeof(double*));
    double **B = (double**)malloc(MATRIX_SIZE * sizeof(double*));
    double **C = (double**)malloc(MATRIX_SIZE * sizeof(double*));
    
    for (int i = 0; i < MATRIX_SIZE; i++) {
        A[i] = (double*)malloc(MATRIX_SIZE * sizeof(double));
        B[i] = (double*)malloc(MATRIX_SIZE * sizeof(double));
        C[i] = (double*)malloc(MATRIX_SIZE * sizeof(double));
    }
    
    // Inicializar matrizes com valores aleatórios
    printf("Inicializando matrizes...\n");
    srand(time(NULL));
    for (int i = 0; i < MATRIX_SIZE; i++) {
        for (int j = 0; j < MATRIX_SIZE; j++) {
            A[i][j] = (double)rand() / RAND_MAX;
            B[i][j] = (double)rand() / RAND_MAX;
        }
    }
    
    // Teste 1: Multiplicação de matrizes
    printf("\n1. TESTE: Multiplicação de Matrizes\n");
    start = clock();
    for (int iter = 0; iter < ITERATIONS; iter++) {
        matrix_multiply(A, B, C, MATRIX_SIZE);
    }
    end = clock();
    cpu_time_used = ((double)(end - start)) / CLOCKS_PER_SEC;
    printf("Tempo total: %.2f segundos\n", cpu_time_used);
    printf("Tempo por iteração: %.4f segundos\n", cpu_time_used / ITERATIONS);
    printf("Operações por segundo: %.2f MFLOPS\n", 
           (2.0 * MATRIX_SIZE * MATRIX_SIZE * MATRIX_SIZE * ITERATIONS) / (cpu_time_used * 1e6));
    
    // Teste 2: Cálculo de números primos
    printf("\n2. TESTE: Cálculo de Números Primos\n");
    int prime_limit = 100000;
    start = clock();
    int prime_count = count_primes(prime_limit);
    end = clock();
    cpu_time_used = ((double)(end - start)) / CLOCKS_PER_SEC;
    printf("Números primos até %d: %d\n", prime_limit, prime_count);
    printf("Tempo de execução: %.4f segundos\n", cpu_time_used);
    
    // Teste 3: Cálculo de séries matemáticas
    printf("\n3. TESTE: Cálculo de Séries Matemáticas\n");
    int series_terms = 1000000;
    start = clock();
    double series_result = calculate_series(series_terms);
    end = clock();
    cpu_time_used = ((double)(end - start)) / CLOCKS_PER_SEC;
    printf("Série (1/n²) com %d termos: %.10f\n", series_terms, series_result);
    printf("Tempo de execução: %.4f segundos\n", cpu_time_used);
    
    // Teste 4: Operações de ponto flutuante
    printf("\n4. TESTE: Operações de Ponto Flutuante\n");
    double flops_sum = 0.0;
    start = clock();
    for (int i = 0; i < 10000000; i++) {
        flops_sum += sin(i) * cos(i) + sqrt(i);
    }
    end = clock();
    cpu_time_used = ((double)(end - start)) / CLOCKS_PER_SEC;
    printf("Resultado: %.2f\n", flops_sum);
    printf("Tempo de execução: %.4f segundos\n", cpu_time_used);
    printf("MFLOPS: %.2f\n", 10000000.0 / (cpu_time_used * 1e6));
    
    // Liberar memória
    for (int i = 0; i < MATRIX_SIZE; i++) {
        free(A[i]);
        free(B[i]);
        free(C[i]);
    }
    free(A);
    free(B);
    free(C);
    
    printf("\n=== BENCHMARK STANDALONE CONCLUÍDO ===\n");
    
    return 0;
}
