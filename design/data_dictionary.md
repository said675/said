# Словарь данных

## clients — клиенты

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| name | VARCHAR | NOT NULL | ФИО клиента |
| contact_phone | VARCHAR | UNIQUE, NOT NULL | Телефон |
| email | VARCHAR | — | Электронная почта |
| registered_at | TIMESTAMPTZ | DEFAULT now() | Дата регистрации |

## gadget — устройства клиентов

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| kind | VARCHAR | — | Тип устройства |
| maker | VARCHAR | — | Производитель |
| mark | VARCHAR | — | Модель |
| unit_serial | VARCHAR | — | Серийный номер |
| client_id | INT | FK → clients.id, ON DELETE SET NULL | Владелец |

## work — каталог работ

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| title | VARCHAR | NOT NULL | Название работы |
| rate | NUMERIC(10,2) | NOT NULL, CHECK (rate >= 0) | Расценка |

## technician — техники

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| full_name | VARCHAR | NOT NULL | ФИО |
| position | VARCHAR | — | Должность |

## order — заказы

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| gadget_id | INT | FK → gadget.id, ON DELETE CASCADE | Устройство |
| tech_id | INT | FK → technician.id, ON DELETE SET NULL | Техник |
| received_on | DATE | — | Дата приёма |
| due_on | DATE | — | Плановый срок |
| finished_on | DATE | — | Фактическая дата завершения |
| logged_at | TIMESTAMPTZ | DEFAULT now() | Время создания записи |

## order_line — позиции заказа

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| id | SERIAL | PK | Идентификатор |
| order_id | INT | FK → order.id, ON DELETE CASCADE | Заказ |
| work_id | INT | FK → work.id, ON DELETE RESTRICT | Работа |
| amount | SMALLINT | NOT NULL, CHECK (amount > 0) | Количество |
| charged_rate | NUMERIC(10,2) | NOT NULL, CHECK (charged_rate >= 0) | Цена на момент оформления |