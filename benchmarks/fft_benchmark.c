#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <complex.h>
#include <mpi.h>
#include <time.h>

// FFT (Fast Fourier Transform) - Benchmark de Processamento de Sinais
// Implementação de FFT 1D usando algoritmo Cooley-Tukey

#define PI 3.14159265358979323846
#define MAX_SIZE 1048576  // 2^20

// Função para gerar sinal de teste
void generate_signal(double complex *signal, int n) {
    srand(time(NULL));
    for (int i = 0; i < n; i++) {
        double t = (double)i / n;
        // Sinal composto: seno + cosseno + ruído
        signal[i] = sin(2 * PI * 10 * t) + cos(2 * PI * 25 * t) + 
                   0.1 * ((double)rand() / RAND_MAX - 0.5);
    }
}

// Função para verificar se n é potência de 2
int is_power_of_2(int n) {
    return (n & (n - 1)) == 0;
}

// FFT recursiva (algoritmo Cooley-Tukey)
void fft_recursive(double complex *x, int n) {
    if (n <= 1) return;
    
    // Dividir em partes pares e ímpares
    double complex *even = malloc(n/2 * sizeof(double complex));
    double complex *odd = malloc(n/2 * sizeof(double complex));
    
    for (int i = 0; i < n/2; i++) {
        even[i] = x[2*i];
        odd[i] = x[2*i + 1];
    }
    
    // FFT recursiva
    fft_recursive(even, n/2);
    fft_recursive(odd, n/2);
    
    // Combinar resultados
    for (int i = 0; i < n/2; i++) {
        double complex t = cexp(-2 * PI * I * i / n) * odd[i];
        x[i] = even[i] + t;
        x[i + n/2] = even[i] - t;
    }
    
    free(even);
    free(odd);
}

// FFT distribuída usando MPI
void fft_distributed(double complex *x, int n, int rank, int size) {
    if (n <= 1) return;
    
    // Distribuir dados entre processos
    int local_n = n / size;
    double complex *local_x = malloc(local_n * sizeof(double complex));
    
    // Scatter dados
    MPI_Scatter(x, local_n, MPI_C_DOUBLE_COMPLEX, local_x, local_n, 
                MPI_C_DOUBLE_COMPLEX, 0, MPI_COMM_WORLD);
    
    // FFT local
    fft_recursive(local_x, local_n);
    
    // Gather resultados
    MPI_Gather(local_x, local_n, MPI_C_DOUBLE_COMPLEX, x, local_n, 
               MPI_C_DOUBLE_COMPLEX, 0, MPI_COMM_WORLD);
    
    free(local_x);
}

// Função para calcular magnitude do espectro
void calculate_magnitude(double complex *fft_result, double *magnitude, int n) {
    for (int i = 0; i < n; i++) {
        magnitude[i] = cabs(fft_result[i]);
    }
}

// Função para encontrar picos no espectro
int find_peaks(double *magnitude, int n, double threshold) {
    int peaks = 0;
    for (int i = 1; i < n-1; i++) {
        if (magnitude[i] > magnitude[i-1] && 
            magnitude[i] > magnitude[i+1] && 
            magnitude[i] > threshold) {
            peaks++;
        }
    }
    return peaks;
}

int main(int argc, char *argv[]) {
    int rank, size;
    double start_time, end_time;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    // Tamanho do sinal (deve ser potência de 2)
    int n = 65536;  // 2^16
    if (argc > 1) {
        n = atoi(argv[1]);
        if (n > MAX_SIZE) n = MAX_SIZE;
        if (!is_power_of_2(n)) {
            // Encontrar a maior potência de 2 menor que n
            n = 1;
            while (n < atoi(argv[1]) && n < MAX_SIZE) {
                n *= 2;
            }
        }
    }
    
    if (rank == 0) {
        printf("==========================================\n");
        printf("    FFT (Fast Fourier Transform)\n");
        printf("==========================================\n");
        printf("Tamanho do sinal: %d pontos\n", n);
        printf("Número de processos: %d\n", size);
        printf("Algoritmo: Cooley-Tukey\n");
        printf("==========================================\n\n");
    }
    
    // Alocar memória
    double complex *signal = malloc(n * sizeof(double complex));
    double complex *fft_result = malloc(n * sizeof(double complex));
    double *magnitude = malloc(n * sizeof(double));
    
    if (rank == 0) {
        printf("Gerando sinal de teste...\n");
        generate_signal(signal, n);
        printf("Sinal gerado: seno(10Hz) + cosseno(25Hz) + ruído\n");
    }
    
    // Copiar sinal para resultado
    if (rank == 0) {
        for (int i = 0; i < n; i++) {
            fft_result[i] = signal[i];
        }
    }
    
    if (rank == 0) {
        printf("Iniciando FFT...\n");
    }
    
    // Medir tempo de execução
    MPI_Barrier(MPI_COMM_WORLD);
    start_time = MPI_Wtime();
    
    // Executar FFT distribuída
    fft_distributed(fft_result, n, rank, size);
    
    MPI_Barrier(MPI_COMM_WORLD);
    end_time = MPI_Wtime();
    
    if (rank == 0) {
        double total_time = end_time - start_time;
        
        // Calcular magnitude do espectro
        calculate_magnitude(fft_result, magnitude, n);
        
        // Encontrar picos no espectro
        double max_magnitude = 0;
        for (int i = 0; i < n; i++) {
            if (magnitude[i] > max_magnitude) {
                max_magnitude = magnitude[i];
            }
        }
        double threshold = max_magnitude * 0.1; // 10% do pico máximo
        int peaks = find_peaks(magnitude, n, threshold);
        
        printf("\n==========================================\n");
        printf("    RESULTADOS FFT\n");
        printf("==========================================\n");
        printf("Tempo de execução: %.4f segundos\n", total_time);
        printf("Taxa de processamento: %.2f MSamples/s\n", n / (total_time * 1e6));
        printf("Picos encontrados no espectro: %d\n", peaks);
        printf("Frequência de Nyquist: %.2f Hz\n", n / 2.0);
        printf("Resolução de frequência: %.4f Hz\n", 1.0 / n);
        printf("==========================================\n");
        
        // Análise do espectro
        printf("Análise do Espectro:\n");
        printf("- Pico máximo: %.2f\n", max_magnitude);
        printf("- Limiar de detecção: %.2f\n", threshold);
        printf("- Frequências detectadas: ");
        
        // Mostrar as primeiras 5 frequências com maior magnitude
        int count = 0;
        for (int i = 1; i < n/2 && count < 5; i++) {
            if (magnitude[i] > threshold) {
                printf("%.2f Hz (%.2f) ", (double)i, magnitude[i]);
                count++;
            }
        }
        printf("\n");
        
        // Classificação de performance
        double msamples_per_sec = n / (total_time * 1e6);
        if (msamples_per_sec > 100) {
            printf("Classificação: ALTA PERFORMANCE\n");
        } else if (msamples_per_sec > 10) {
            printf("Classificação: PERFORMANCE MODERADA\n");
        } else {
            printf("Classificação: PERFORMANCE BÁSICA\n");
        }
        printf("==========================================\n");
    }
    
    // Liberar memória
    free(signal);
    free(fft_result);
    free(magnitude);
    
    MPI_Finalize();
    return 0;
}
