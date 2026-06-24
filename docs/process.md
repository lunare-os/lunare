WIP Process data structure

| Key       | Lua Type         | Description                  |
| --------- | ---------------- | ---------------------------- |
| pid       | number           | Process ID                   |
| ppid      | number           | Parent Process ID            |
| state     | number           | Current state of the process |
| coro      | thread           | Entrypoint of the process    |
| children  | table\<int,bool> | List of the process children |
| exit_code | number/nil       | Exit code of the process     |
TODO in future:
- owner id
- group id (?)
- file descriptors
- signals queue
- more (?)
