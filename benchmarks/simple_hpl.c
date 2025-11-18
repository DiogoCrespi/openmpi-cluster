#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <mpi.h>

// HPL Simplificado - Benchmark de Álgebra Linear
// Implementação segura de multiplicação de matrizes distribuída

#define MAX_SIZE 1000

// Função para gerar matriz aleatória
void generate_matrix(double *A, int n) {
    srand(time(NULL));
    for (int i = 0; i < n * n; i++) {
        A[i] = (double)rand() / RAND_MAX;
    }
}

// Função para multiplicação de matrizes distribuída
void distributed_matrix_multiply(double *A, double *B, double *C, int n, int rank, int size) {
    int rows_per_proc = n / size;
    int start_row = rank * rows_per_proc;
    int end_row = (rank == size - 1) ? n : (rank + 1) * rows_per_proc;
    
    // Cada processo calcula suas linhas
    for (int i = start_row; i < end_row; i++) {
        for (int j = 0; j < n; j++) {
            C[i * n + j] = 0.0;
            for (int k = 0; k < n; k++) {
                C[i * n + j] += A[i * n + k] * B[k * n + j];
            }
        }
    }
    
    // Coletar resultados de todos os processos
    MPI_Allgather(MPI_IN_PLACE, 0, MPI_DATATYPE_NULL,
                  C, rows_per_proc * n, MPI_DOUBLE, MPI_COMM_WORLD);
}

// Função para calcular performance em GFLOPS
double calculate_gflops(int n, double time) {
    // Operações: 2 * n^3
    double operations = 2.0 * n * n * n;
    return operations / (time * 1e9); // Convert to GFLOPS
}

int main(int argc, char *argv[]) {
    int rank, size;
    double start_time, end_time;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    // Tamanho da matriz (pode ser passado como argumento)
    int n = 500;  // Tamanho menor para evitar problemas de memória
    if (argc > 1) {
        n = atoi(argv[1]);
        if (n > MAX_SIZE) n = MAX_SIZE;
    }
    
    if (rank == 0) {
        printf("==========================================\n");
        printf("    HPL SIMPLIFICADO - ÁLGEBRA LINEAR\n");
        printf("==========================================\n");
        printf("Tamanho da matriz: %dx%d\n", n, n);
        printf("Número de processos: %d\n", size);
        printf("Algoritmo: Multiplicação de Matrizes\n");
        printf("==========================================\n\n");
    }
    
    // Alocar memória
    double *A = (double*)malloc(n * n * sizeof(double));
    double *B = (double*)malloc(n * n * sizeof(double));
    double *C = (double*)malloc(n * n * sizeof(double));
    
    if (A == NULL || B == NULL || C == NULL) {
        if (rank == 0) {
            printf("Erro: Não foi possível alocar memória!\n");
        }
        MPI_Finalize();
        return 1;
    }
    
    if (rank == 0) {
        printf("Inicializando matrizes...\n");
        generate_matrix(A, n);
        generate_matrix(B, n);
    }
    
    // Distribuir matrizes para todos os processos
    MPI_Bcast(A, n * n, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    MPI_Bcast(B, n * n, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    
    if (rank == 0) {
        printf("Iniciando multiplicação de matrizes...\n");
    }
    
    // Medir tempo de execução
    MPI_Barrier(MPI_COMM_WORLD);
    start_time = MPI_Wtime();
    
    // Executar multiplicação de matrizes
    distributed_matrix_multiply(A, B, C, n, rank, size);
    
    MPI_Barrier(MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        double total_time = end_time - start_time;
        double gflops = calculate_gflops(n, total_time);
        
        printf("\n==========================================\n");
        printf("    RESULTADOS HPL SIMPLIFICADO\n");
        printf("==========================================\n");
        printf("Tempo de execução: %.4f segundos\n", total_time);
        printf("Performance: %.2f GFLOPS\n", gflops);
        printf("Operações: %.2e\n", 2.0 * n * n * n);
        printf("==========================================\n");
        
        // Classificação de performance
        if (gflops > 1.0) {
            printf("Classificação: ALTA PERFORMANCE\n");
        } else if (gflops > 0.1) {
            printf("Classificação: PERFORMANCE MODERADA\n");
        } else {
            printf("Classificação: PERFORMANCE BÁSICA\n");
        }
        printf("==========================================\n");
    }
    
    // Liberar memória
    free(A);
    free(B);
    free(C);
    
    MPI_Finalize();
    return 0;
}
