base caddy file: /etc/caddy/Caddyfile

base webroot: /var/www/html

정적 배포 시
    /var/www/[dir] 으로 하는 것이 좋은 편

    cp 명령어는 `sudo cp -r dist/* /var/www/[dir]`

Caddyfile 수정 후
    `sudo cp Caddyfile /etc/caddy/Caddyfile`

파일 추가 후 reload
    `sudo systemctl reload caddy`

Caddyfile 구성 시 주의!

1. 이렇게 하면 try_files가 요청 자체를 만들어버려서 
같은 block에 있는 경우 route로 묶이지 않습니다!
    ```
    handle /kepco/* {
    reverse_proxy ...
    }

    try_files {path} {path}/ /index.html
    ```

    이 경우 아래와 같이 route + handle로 묶으면 문제 없이 reverse proxy + spa 라우팅이 가능합니다!

    ```
    route {
        handle /kepco/* {
            reverse_proxy ...
        }

        handle {
            try_files {path} {path}/ /index.html
        }
    }
    ```

    route 안의 handle block은 서로 배타적 + 하향식 평가 → 가장 먼저 매칭되는 handle 실행

    try_files는 실행되는 순간 응답을 만들어 요청 처리를 종료
    - reverse proxy와 index.html(try_files)이 응답 후보로 채택되지만, try_files의 로직으로 인해 index.html이 최종 응답으로 채택



