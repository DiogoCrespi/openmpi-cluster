#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <mpi.h>

// HPL (High Performance Linpack) - Benchmark de Computação Científica
// Implementação simplificada do algoritmo de decomposição LU

#define MAX_SIZE 2000
#define BLOCK_SIZE 64

// Função para gerar matriz aleatória
void generate_matrix(double *A, int n) {
    srand(time(NULL));
    for (int i = 0; i < n * n; i++) {
        A[i] = (double)rand() / RAND_MAX;
    }
}

// Função para decomposição LU (algoritmo principal do HPL)
void lu_decomposition(double *A, int n, int rank, int size) {
    int rows_per_proc = n / size;
    int start_row = rank * rows_per_proc;
    int end_row = (rank == size - 1) ? n : (rank + 1) * rows_per_proc;
    
    for (int k = 0; k < n; k++) {
        // Determinar qual processo tem a linha k
        int owner = k / rows_per_proc;
        if (owner >= size) owner = size - 1;
        
        // Broadcast da linha k para todos os processos
        if (rank == owner) {
            int local_k = k - start_row;
            MPI_Bcast(&A[local_k * n], n, MPI_DOUBLE, owner, MPI_COMM_WORLD);
        } else {
            MPI_Bcast(&A[0], n, MPI_DOUBLE, owner, MPI_COMM_WORLD);
        }
        
        // Aplicar eliminação gaussiana
        for (int i = start_row; i < end_row; i++) {
            if (i > k) {
                double factor = A[(i - start_row) * n + k] / A[k];
                for (int j = k + 1; j < n; j++) {
                    A[(i - start_row) * n + j] -= factor * A[k * n + j];
                }
                A[(i - start_row) * n + k] = factor;
            }
        }
    }
}

// Função para resolver sistema linear Ax = b
void solve_linear_system(double *A, double *b, double *x, int n, int rank, int size) {
    int rows_per_proc = n / size;
    int start_row = rank * rows_per_proc;
    int end_row = (rank == size - 1) ? n : (rank + 1) * rows_per_proc;
    
    // Forward substitution (Ly = b)
    for (int i = 0; i < n; i++) {
        if (i >= start_row && i < end_row) {
            int local_i = i - start_row;
            x[i] = b[i];
            for (int j = 0; j < i; j++) {
                x[i] -= A[local_i * n + j] * x[j];
            }
        }
        MPI_Bcast(&x[i], 1, MPI_DOUBLE, i / rows_per_proc, MPI_COMM_WORLD);
    }
    
    // Backward substitution (Ux = y)
    for (int i = n - 1; i >= 0; i--) {
        if (i >= start_row && i < end_row) {
            int local_i = i - start_row;
            for (int j = i + 1; j < n; j++) {
                x[i] -= A[local_i * n + j] * x[j];
            }
            x[i] /= A[local_i * n + i];
        }
        MPI_Bcast(&x[i], 1, MPI_DOUBLE, i / rows_per_proc, MPI_COMM_WORLD);
    }
}

// Função para calcular performance em GFLOPS
double calculate_gflops(int n, double time) {
    // Operações: 2/3 * n^3 + 2 * n^2
    double operations = (2.0/3.0) * n * n * n + 2.0 * n * n;
    return operations / (time * 1e9); // Convert to GFLOPS
}

int main(int argc, char *argv[]) {
    int rank, size;
    double start_time, end_time;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    // Tamanho da matriz (pode ser passado como argumento)
    int n = MAX_SIZE;
    if (argc > 1) {
        n = atoi(argv[1]);
        if (n > MAX_SIZE) n = MAX_SIZE;
    }
    
    if (rank == 0) {
        printf("==========================================\n");
        printf("    HPL (High Performance Linpack)\n");
        printf("==========================================\n");
        printf("Tamanho da matriz: %dx%d\n", n, n);
        printf("Número de processos: %d\n", size);
        printf("Algoritmo: Decomposição LU\n");
        printf("==========================================\n\n");
    }
    
    // Alocar memória
    int rows_per_proc = n / size;
    double *A = (double*)malloc(rows_per_proc * n * sizeof(double));
    double *b = (double*)malloc(n * sizeof(double));
    double *x = (double*)malloc(n * sizeof(double));
    
    if (rank == 0) {
        printf("Inicializando matriz e vetor...\n");
    }
    
    // Gerar matriz e vetor
    if (rank == 0) {
        generate_matrix(A, n);
        for (int i = 0; i < n; i++) {
            b[i] = (double)rand() / RAND_MAX;
        }
    }
    
    // Distribuir matriz para todos os processos
    MPI_Scatter(A, rows_per_proc * n, MPI_DOUBLE, A, rows_per_proc * n, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    MPI_Bcast(b, n, MPI_DOUBLE, 0, MPI_COMM_WORLD);
    
    if (rank == 0) {
        printf("Iniciando decomposição LU...\n");
    }
    
    // Medir tempo de execução
    MPI_Barrier(MPI_COMM_WORLD);
    start_time = MPI_Wtime();
    
    // Executar decomposição LU
    lu_decomposition(A, n, rank, size);
    
    MPI_Barrier(MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        double total_time = end_time - start_time;
        double gflops = calculate_gflops(n, total_time);
        
        printf("\n==========================================\n");
        printf("    RESULTADOS HPL\n");
        printf("==========================================\n");
        printf("Tempo de execução: %.4f segundos\n", total_time);
        printf("Performance: %.2f GFLOPS\n", gflops);
        printf("Operações: %.2e\n", (2.0/3.0) * n * n * n + 2.0 * n * n);
        printf("==========================================\n");
        
        // Classificação de performance
        if (gflops > 10.0) {
            printf("Classificação: SUPERCOMPUTADOR\n");
        } else if (gflops > 1.0) {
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
    free(b);
    free(x);
    
    MPI_Finalize();
    return 0;
}
