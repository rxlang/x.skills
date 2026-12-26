# fiso-ipc/shm_worker.x — 共享内存 + 命名信号量（Linux glibc 可用；bionic 会抛 OSError）
# 同一进程内演示 shm_create / shm_write_i64 / shm_read_i64 / sem_open / sem_post / sem_wait
import fiso

name = "/xskills_ipc_shm"
sem_name = "/xskills_ipc_sem"
try:
    shm = fiso.shm_create(name, 64, 420, True)
    sem = fiso.sem_open(sem_name, fiso.O_CREAT | fiso.O_RDWR, 0, 420)
    # 写者：写入两个 i64 然后 sem_post 通知读者
    fiso.shm_write_i64(shm, 0, 1001)
    fiso.shm_write_i64(shm, 8, 2048)
    fiso.sem_post(sem)
    # 读者：等待信号量后读取
    assert fiso.sem_wait(sem, 3000) == True
    assert fiso.shm_read_i64(shm, 0) == 1001
    assert fiso.shm_read_i64(shm, 8) == 2048
    print("shm + sem OK")
    fiso.sem_close(sem); fiso.sem_unlink(sem_name)
    fiso.shm_close(shm); fiso.shm_unlink(name)
except OSError as e:
    print("shm_worker SKIP（bionic 不支持 shm_open）: " + str(e))
