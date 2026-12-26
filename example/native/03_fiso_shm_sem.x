# 非标准库 @rxlang/fiso：POSIX 共享内存 + 命名信号量（Android/bionic 下不可用，会抛 OSError）
import fiso

name = "/xskills_demo_shm"
sem_name = "/xskills_demo_sem"
try:
    shm = fiso.shm_create(name, 64, 420, True)
    sem = fiso.sem_open(sem_name, fiso.O_CREAT | fiso.O_RDWR, 1, 420)
    fiso.shm_write_i64(shm, 0, 2026)
    fiso.sem_wait(sem)
    assert fiso.shm_read_i64(shm, 0) == 2026
    fiso.sem_post(sem)
    fiso.sem_close(sem); fiso.sem_unlink(sem_name)
    fiso.shm_close(shm); fiso.shm_unlink(name)
    print("03_fiso_shm_sem OK")
except OSError as e:
    print("03_fiso_shm_sem SKIP（bionic 无 shm_open/mqueue）: " + str(e))
