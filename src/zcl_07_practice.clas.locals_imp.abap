*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations
INTERFACE lif_output.
  TYPES t_output TYPE string.
  TYPES tt_output TYPE STANDARD TABLE OF t_output WITH NON-UNIQUE DEFAULT KEY.
  METHODS get_output
    RETURNING VALUE(r_result) TYPE tt_output.

ENDINTERFACE.

CLASS lcl_flight DEFINITION ABSTRACT.

  PUBLIC SECTION.
    INTERFACES lif_output.
    ALIASES get_output FOR lif_output~get_output.

    TYPES: BEGIN OF st_connection_details,
             airport_from_id TYPE /dmo/airport_from_id,
             airport_to_id   TYPE /dmo/airport_to_id,
             departure_time  TYPE /dmo/flight_departure_time,
             arrival_time    TYPE /dmo/flight_arrival_time,
             duration        TYPE i,
           END OF st_connection_details.

    TYPES tab TYPE STANDARD TABLE OF REF TO lcl_flight WITH DEFAULT KEY.
    CLASS-METHODS class_constructor.

    DATA carrier_id       TYPE /dmo/carrier_id READ-ONLY.
    DATA connection_id    TYPE /dmo/connection_id READ-ONLY.
    DATA flight_date      TYPE /dmo/flight_date READ-ONLY.

    METHODS constructor
      IMPORTING
        i_carrier_id    TYPE /dmo/carrier_id
        i_connection_id TYPE /dmo/connection_id
        i_flight_date   TYPE /dmo/flight_date.

    METHODS get_connection_details
      RETURNING VALUE(r_result) TYPE st_connection_details.

  PROTECTED SECTION.
    DATA plane_type           TYPE /dmo/plane_type_id.
    DATA connection_details   TYPE st_connection_details.

    METHODS get_description
      RETURNING VALUE(r_result) TYPE string_table.

  PRIVATE SECTION.
    TYPES: BEGIN OF st_connection,
             carrier_id      TYPE /dmo/carrier_id,
             connection_id   TYPE /dmo/connection_id,
             airport_from_id TYPE /dmo/airport_from_id,
             airport_to_id   TYPE /dmo/airport_to_id,
             departure_time  TYPE /dmo/flight_departure_time,
             arrival_time    TYPE /dmo/flight_arrival_time,
*             from_timezone   TYPE timezone,
*             to_timezone     TYPE timezone,
             duration        TYPE i,
           END OF st_connection.


TYPES tt_connections TYPE HASHED TABLE OF st_connection WITH UNIQUE KEY carrier_id connection_id.

CLASS-DATA connections TYPE tt_connections.

ENDCLASS.

CLASS lcl_flight IMPLEMENTATION.

  METHOD class_constructor.
  DATA(today) = cl_abap_context_info=>get_system_date(  ).

    SELECT FROM ( /lrn/connection as c
    LEFT OUTER JOIN /lrn/airport as f
    on c~airport_from_id = f~airport_id )
    LEFT OUTER JOIN /lrn/airport as t
    on c~airport_to_id = t~airport_id
    FIELDS c~carrier_id, c~connection_id, c~airport_from_id, c~airport_to_id,
            c~departure_time, c~arrival_time, div(
            tstmp_seconds_between(
            tstmp1 = dats_tims_to_tstmp( date = @today, time = c~departure_time, tzone = f~timzone,
                                            on_error = @sql_dats_tims_to_tstmp=>set_to_null ),
            tstmp2 = dats_tims_to_tstmp( date = @today, time = c~arrival_time, tzone = t~timzone,
                                            on_error = @sql_dats_tims_to_tstmp=>set_to_null ) ), 60 ) as duration
    into table @connections.

  ENDMETHOD.

  METHOD lif_output~get_output.

  ENDMETHOD.

  METHOD constructor.
    me->carrier_id    = i_carrier_id.
    me->connection_id = i_connection_id.
    me->flight_date   = i_flight_date.

  ENDMETHOD.

  METHOD get_connection_details.
    r_result = connection_details.
  ENDMETHOD.

  METHOD get_description.
    DATA txt TYPE string.
    txt = 'Flight &carrid& &connid& on &date& from &from& to &to&'(005).
    txt = replace( val = txt sub = '&carrid&' with = carrier_id ).
    txt = replace( val = txt sub = '&connid&' with = connection_id ).
    txt = replace( val = txt sub = '&date&'   with = |{ flight_date DATE = USER }| ).
    txt = replace( val = txt sub = '&from&'   with = connection_details-airport_from_id ).
    txt = replace( val = txt sub = '&to&'     with = connection_details-airport_to_id ).
    APPEND txt TO r_result.
    APPEND |{ 'Planetype:'(006) } { plane_type }| TO r_result.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_PASSENGER_FLIGHT DEFINITION INHERITING FROM lcl_flight.

  PUBLIC SECTION.
    TYPES tt_flights TYPE STANDARD TABLE OF REF TO lcl_passenger_flight
                       WITH DEFAULT KEY.


    METHODS constructor
      IMPORTING
        i_carrier_id    TYPE /dmo/carrier_id
        i_connection_id TYPE /dmo/connection_id
        i_flight_date   TYPE /dmo/flight_date.


    CLASS-METHODS get_flight_by_carrier
      IMPORTING
                i_carrier_id             TYPE /dmo/carrier_id
      RETURNING VALUE(flight_by_carrier) TYPE tt_flights  .

    METHODS get_free_seats
      RETURNING VALUE(returned_free_seates) TYPE i.
  PROTECTED SECTION.

    METHODS get_description REDEFINITION.

  PRIVATE SECTION.

    DATA seats_max TYPE i.
    DATA seats_occupied TYPE i.
    DATA seats_free TYPE i.
    DATA price TYPE /dmo/flight_price.
    DATA currency TYPE /dmo/currency_code.

ENDCLASS.

CLASS lcl_PASSENGER_FLIGHT IMPLEMENTATION.

  METHOD constructor.

    super->constructor( i_carrier_id = i_carrier_id
    i_connection_id = i_connection_id
    i_flight_date = i_flight_date ).


  ENDMETHOD.

  METHOD get_flight_by_carrier.

  ENDMETHOD.

  METHOD get_free_seats.

    returned_free_seates = seats_max - seats_occupied.
  ENDMETHOD.

  METHOD get_description.
    seats_free = get_free_seats( ).
    r_result = super->get_description( ).
    APPEND |{ 'Maximum Seats:'(007) } { seats_max }|  TO r_result.
    APPEND |{ 'Occupied Seats:'(008) } { seats_occupied }| TO r_result.
    APPEND |{ 'Free Seats:'(009) } { seats_free }|    TO r_result.
    APPEND |{ 'Ticket Price:'(010) } { price CURRENCY = currency } { currency }| TO r_result.
    APPEND |{ 'Duration:'(011) } { connection_details-duration } { 'minutes'(012) }| TO r_result.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_cargo_flight DEFINITION INHERITING FROM lcl_flight.

  PUBLIC SECTION.

    TYPES tt_flights TYPE STANDARD TABLE OF REF TO lcl_cargo_flight WITH DEFAULT KEY.

    METHODS constructor
      IMPORTING
        i_carrier_id    TYPE /dmo/carrier_id
        i_connection_id TYPE /dmo/connection_id
        i_flight_date   TYPE /dmo/flight_date.

    METHODS get_free_capacity
      RETURNING VALUE(returned_free_capacity) TYPE i.

    CLASS-METHODS get_flights_by_carrier
      IMPORTING i_carrier_id            TYPE /dmo/carrier_id
      RETURNING VALUE(returned_flights) TYPE tt_flights.

  PROTECTED SECTION.
    METHODS get_description REDEFINITION.
  PRIVATE SECTION.

    DATA maximum_load TYPE i.
    DATA actual_load TYPE i.
    DATA load_unit TYPE c LENGTH 3.

ENDCLASS.

CLASS lcl_cargo_flight IMPLEMENTATION.

  METHOD constructor.

    super->constructor( i_carrier_id = i_carrier_id
    i_connection_id = i_connection_id
    i_flight_date = i_flight_date ).

  ENDMETHOD.

  METHOD get_free_capacity.
    returned_free_capacity = maximum_load - actual_load.
  ENDMETHOD.

  METHOD get_flights_by_carrier.

  ENDMETHOD.

  METHOD get_description.
    r_result = super->get_description(  ).
    APPEND |{ 'Maximum Load:'(013) } { maximum_load } { load_unit }|        TO r_result.
    APPEND |{ 'Free Capacity:'(014) } { get_free_capacity( ) } { load_unit }| TO r_result.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_carrier DEFINITION CREATE PRIVATE.

  PUBLIC SECTION.

    INTERFACES lif_output.
    ALIASES get_output FOR lif_output~get_output.

    TYPES: tt_carriers TYPE STANDARD TABLE OF REF TO lcl_carrier WITH DEFAULT KEY.
    METHODS constructor
      IMPORTING
        i_carrier_id TYPE /dmo/carrier_id.

    CLASS-METHODS get_instance
      IMPORTING i_carrier_id            TYPE /dmo/carrier_id
      RETURNING VALUE(returned_carrier) TYPE REF TO lcl_carrier
      RAISING   zcx_07_failed.
    DATA carrier_id TYPE /dmo/carrier_id READ-ONLY.
    DATA name TYPE /dmo/carrier_name READ-ONLY.


  PROTECTED SECTION.
  PRIVATE SECTION.


    DATA currency_code TYPE /dmo/currency_code.
    DATA flights TYPE lcl_flight=>tab.
    DATA pf_count TYPE i.
    DATA cf_count TYPE i.

    METHODS get_average_free_seats
      RETURNING VALUE(sum_of_free_seats) TYPE i.



    CLASS-DATA instances TYPE tt_carriers.

ENDCLASS.

CLASS lcl_carrier IMPLEMENTATION.

  METHOD constructor.

    me->carrier_id = i_carrier_id.

    DATA(passenger_flights) = lcl_passenger_flight=>get_flight_by_carrier( i_carrier_id = i_carrier_id ).
    pf_count = lines( passenger_flights ) .

    LOOP AT passenger_flights INTO DATA(pflight).
      APPEND pflight TO flights.
    ENDLOOP.

    DATA(cargo_flights) = lcl_cargo_flight=>get_flights_by_carrier( i_carrier_id = i_carrier_id ).
    cf_count = lines( cargo_flights ).

    LOOP AT cargo_flights INTO DATA(cflights).
      APPEND cflights TO flights.
    ENDLOOP.


  ENDMETHOD.

  METHOD get_instance.
    SELECT SINGLE FROM /lrn/carrier
    FIELDS concat_with_space( carrier_id, name, 1 ) AS name, currency_code
    WHERE carrier_id = @i_carrier_id
    INTO @DATA(details).

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_07_failed
        EXPORTING
          textid     = zcx_07_failed=>carrier_not_exist
          carrier_id = i_carrier_id.

    ENDIF.

    AUTHORITY-CHECK
     OBJECT '/LRN/CARR'
     ID '/LRN/CARR' FIELD i_carrier_id
     ID 'ACTVT'     FIELD '03'.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_07_failed
        EXPORTING
          textid     = zcx_07_failed=>carrier_no_read_auth
*         previous   =
          carrier_id = i_carrier_id.
    ENDIF.

    TRY.
        returned_carrier = instances[ table_line->carrier_id = i_carrier_id ].
      CATCH cx_sy_itab_line_not_found.
        returned_carrier = NEW #( i_carrier_id = i_carrier_id ).
        returned_carrier->name          = details-name.
        returned_carrier->currency_code = details-currency_code.
        APPEND returned_carrier TO instances.
    ENDTRY.

  ENDMETHOD.




  METHOD lif_output~get_output.

    APPEND |{ 'Carrier Name:'(015) } { name }|                        TO r_result.
    APPEND |{ 'Passenger Flights:'(016) } { pf_count }|               TO r_result.
    APPEND |{ 'Average free seats:'(017) } { get_average_free_seats( ) }| TO r_result.
    APPEND |{ 'Cargo Flights:'(018) } { cf_count }|                   TO r_result.


  ENDMETHOD.

  METHOD get_average_free_seats.

    IF pf_count = 0.
      sum_of_free_seats = 0.
    ELSE.
      sum_of_free_seats = REDUCE #(
      INIT i = 0
      FOR flight IN flights
      WHERE ( table_line IS INSTANCE OF lcl_passenger_flight )
      NEXT i += CAST lcl_passenger_flight( flight )->get_free_seats(  )
      ) / pf_count.


    ENDIF.

  ENDMETHOD.

ENDCLASS.

