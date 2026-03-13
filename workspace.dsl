workspace "Система бронирования отелей" {
    model {
        guest = person "Гость" "Неавторизованный пользователь, который может только просматривать"
        user = person "Зарегистрированный пользователь" "Авторизованный пользователь, который может бронировать отели"
        manager = person "Администратор отеля" "Представитель отеля, управляющий информацией о нем"
        admin = person "Системный администратор" "Управляет системой"

        paymentSystem = softwareSystem "Эквайринг" "Внешняя система для обработки платежей" {
            tags "external"
        }
        emailSystem = softwareSystem "Email-сервис" "Внешний сервис для отправки email пользователям" {
            tags "external"
        }

        bookingSystem = softwareSystem "Система бронирования отелей" "Позволяет пользователям искать и бронировать отели, а администраторам отелей управлять ими." {
            userWebApp = container "Веб-приложение пользователя" "Предоставляет пользовательский интерфейс для поиска отелей и управлением бронирования" "Frontend Framework + JS"  {
                tags "container"
            }
            
            userGateway = container "UserGateway" "API для пользователей. Сервис маршрутизирует запросы к другим сервисам, аунтефикация, авторизация;" "C++ POCO" {
                tags "container"
            }

            managerWebApp = container "Веб-приложение администратора отеля" "Предоставляет пользовательский интерфейс для управления своим отелем" "Frontend Framework + JS"  {
                tags "container"
            }
            
            managerGateway = container "ManagerGateway" "API для администраторов отелей. Сервис маршрутизирует запросы к другим сервисам, аунтефикация, авторизация" "C++ POCO" {
                tags "container"
            }

            adminWebApp = container "Веб-приложение администратора платформы" "Предоставляет пользовательский интерфейс для поиска пользователей и других функций необходимых для администрирования" "Frontend Framework + JS"  {
                tags "container"
            }
            
            adminGateway = container "AdminGateway" "API для администраторов системы. Сервис маршрутизирует запросы к другим сервисам, аунтефикация, авторизация" "C++ POCO" {
                tags "container"
            }
            
            userService = container "UserService" "Управляет учетными записями и профилями пользователей. Отвечает за аунтефикацию и хранения прав доступа пользователей" "C++ POCO" {
                tags "container"
            }
            userDb = container "БД UserService" "Хранит данные пользователей: логин, хеш посоленного пароля, имя, фамилию. Хранит все кабинеты администраторов отелей и какие пользователи имеют к ним доступ" "PostgreSQL" {
                tags "database"
            }

            hotelService = container "HotelService" "Управляет отелями. Отвечает за хранение, фильтрацию и поиск отелей" "C++ POCO" {
                tags "container"
            }
            hotelDb = container "БД HotelService" "Хранит данные отелей: название, город, кабинет администратора, а также категории номеров" "PostgreSQL" {
                tags "database"
            }

            bookingService = container "BookingService" "Управляет номерами и бронями. Отвечает за бронирование номеров" "C++ POCO" {
                tags "container"
            }
            bookingDb = container "БД BookingService" "Хранит бронирования: категория номера, даты брони, кто забронировал, статус брони" "PostgreSQL" {
                tags "database"
            }

            metricsService = container "MetricsService" "Хранит исторические данные о действиях пользователей, по которым могут строится дашборды (в будущем, пока что только для аудита)" "C++ POCO" {
                tags "container"
            }
            metricsDb = container "БД MetricsService" "Хранит события: кто сделал, когда сделал, что сделал. MatView для метрик по этим данным" "Clickhouse" {
                tags "database"
            }

            emailHandler = container "Отправщик email" "Асинхронно отправляет email из системы во внешнюю систему" "C++ POCO" {
                tags "container"
            }

            imagesS3 = container "Открытое файловое хранилище" "Хранит изображения для отелей и номеров" "S3" {
                tags "database"
            }
        }

        guest -> bookingSystem "Ищет отели, только просматривает"
        user -> bookingSystem "Ищет отели и бронирует их"
        manager -> bookingSystem "Управляет своим отелем в системе"
        admin -> bookingSystem "Администрирует систему"

        bookingSystem -> paymentSystem "Обрабатывает платежные транзакции" 
        bookingSystem -> emailSystem "Отправляет письма с регистрацией и информацией о бронировании"


        guest -> userWebApp "Использует сайт для просмотра отелей" "REST"
        user -> userWebApp "Использует сайт для просмотра отелей и бронирования номеров" "REST"
        manager -> managerWebApp "Управляет отелями через сайт" "REST"
        admin -> adminWebApp "Администрирует систему через панель админа" "REST"

        userWebApp -> userGateway "Отправляет запросы и метрики (клики по отелям, просмотры)" "REST"
        managerWebApp -> managerGateway "Отправляет запросы" "REST"
        adminWebApp -> adminGateway "Отправляет запросы" "REST"

        userWebApp -> imagesS3 "Получает картинки отелей/номеров" "REST"
        managerWebApp -> imagesS3 "Получает картинки отелей/номеров" "REST"
        adminWebApp -> imagesS3 "Получает картинки отелей/номеров" "REST"

        userGateway -> userService "Получает информацию о пользователе, аунтефицирует пользователя" "gRPC"
        userGateway -> hotelService "Получает информацию об отелях, поиск отелей" "gRPC"
        userGateway -> bookingService "Управляет своими бронированиями отелей" "gRPC"
        userGateway -> metricsService "Отправляет события о действиях пользователя" "Kafka"

        managerGateway -> userService "Получает информацию о пользователе, аунтефицирует пользователя, проверяет его права для определенного отеля" "gRPC"
        managerGateway -> hotelService "Управление отелем" "gRPC"
        managerGateway -> bookingService "Просмотр бронирований от пользователей" "gRPC"
        managerGateway -> imagesS3 "Добавление новых картинок к отелям" "REST"

        adminGateway -> userService "Получает информацию о пользователях системы, аунтефицирует админа" "gRPC"
        adminGateway -> hotelService "Управление отелями" "gRPC"
        adminGateway -> bookingService "Управление бронированиями" "gRPC"
        adminGateway -> imagesS3 "Добавление новых картинок к отелям" "REST"

        bookingService -> paymentSystem "Создает платеж для бронирования номера" "REST"
        user -> paymentSystem "Пользователь оплачивает бронирование"
        paymentSystem -> bookingService "Подтверждает или отклоняет платеж" "REST"

        bookingService -> emailHandler "Отправляет уведомления на почту о состоянии брони пользователя" "Kafka"
        bookingService -> metricsService "Отправляет события о бронировании" "Kafka"
        bookingService -> bookingDb "Читает/Записывает" "JDBC"

        userService -> metricsService "Отправляет события о регистрации пользователей" "Kafka"
        userService -> emailHandler "Отправляет сообщения о регистрации пользователя" "Kafka"
        userService -> userDb "Читает/Записывает" "JDBC"

        emailHandler -> emailSystem "Отправляет сообщения из очереди на почту" "REST"

        hotelService -> hotelDb "Читает/Записывает" "JDBC"

        metricsService -> metricsDb "Читает/Записывает" "SQL"
    }

    views {
        systemContext bookingSystem "SystemContext" "Диаграмма контекста системы бронирования отелей" {
            include guest
            include user
            include manager
            include admin
            include paymentSystem
            include emailSystem
            autolayout lr
        }

        container bookingSystem "Containers" "Диаграмма контейнеров системы бронирования отелей" {
            include *
            autolayout lr
        }

        dynamic bookingSystem "CreateBooking" "Динамическая диаграмма для сценария создания бронирования" {
            user -> userWebApp "1. Пользователь нажимает кнопку забронировать"
            userWebApp -> userGateway "2. Web Application отправляет запрос с данными о бронировании POST /api/bookings" 
            userGateway -> userService "3. Проверяет JWT токен пользователя"
            userGateway -> bookingService "4. Создает запись о неподтвержденном бронировании пользователя"
            bookingService -> paymentSystem "5. Создает платежную форму для оплаты брони. Возвращаем пользователю редирект на платежную форму"
            user -> paymentSystem "6. Оплачивает бронь"
            paymentSystem -> bookingService "7. Подтвержает оплату брони, а сервис самостоятельно подтвержает бронь"
            bookingService -> emailHandler "8. Отправляет email об успешной брони"
            bookingService -> metricsService "9. Отправляет событие об успешной брони"
        }

        styles {
            element "person" {
                shape person
                background #00305F
                color #ffffff
            }
            element "softwareSystem" {
                background #3297FB
                color #ffffff
            }
            element "container" {
                shape roundedbox
                background #3297FB
                color #ffffff
            }
            element "database" {
                shape cylinder
                background #3297FB
                color #ffffff
            }
            element "external" {
                background #787878
                color #ffffff
            }
        }
        
        theme default
    }
}