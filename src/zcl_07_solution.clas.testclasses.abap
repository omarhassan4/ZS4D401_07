*"* use this source file for your ABAP unit test classes
CLASS ltcl_find_flights DEFINITION FINAL FOR TESTING
  DURATION MEDIUM
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS:
      test_find_cargo_flight FOR TESTING RAISING cx_static_check.
ENDCLASS.


CLASS ltcl_find_flights IMPLEMENTATION.

  METHOD test_find_cargo_flight.
    SELECT SINGLE
    FROM /lrn/cargoflight
    FIELDS carrier_id, connection_id, flight_date, airport_from_id, airport_to_id
    WHERE maximum_load - actual_load >= 1
    INTO @DATA(some_flight_data)  .

    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( 'No suitable data in table /LRN/CARGOFLIGHT' ).
    ENDIF.

    TRY.
        DATA the_carrier TYPE REF TO lcl_carrier.
        the_carrier = NEW #( i_carrier_id = some_flight_data-carrier_id ).
      CATCH cx_abap_invalid_value.
        cl_abap_unit_assert=>fail( 'Unable to instantiate lcl_carrier' ).
    ENDTRY.

    the_carrier->find_cargo_flight(
      EXPORTING
        i_airport_from_id = some_flight_data-airport_from_id
        i_airport_to_id   = some_flight_data-airport_to_id
        i_from_date       = some_flight_data-flight_date
        i_cargo           = 1
      IMPORTING
        e_flight          = DATA(flight)
        e_days_later      = DATA(days_later)
    ).

*    IF flight IS INITIAL.
*      cl_abap_unit_assert=>fail( 'returned value for flight was invalid' ).
*    ENDIF.

    cl_abap_unit_assert=>assert_bound(
      EXPORTING
        act              = flight
        msg              = 'returned value for flight was invalid'
*        level            = if_abap_unit_constant=>severity-medium
*        quit             = if_abap_unit_constant=>quit-test
*      RECEIVING
*        assertion_failed =
    ).

    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = days_later
        exp                  = 0
*        ignore_hash_sequence = abap_false
*        tol                  =
        msg                  = 'Days are 0'
*        level                = if_abap_unit_constant=>severity-medium
*        quit                 = if_abap_unit_constant=>quit-test
*      RECEIVING
*        assertion_failed     =
    ).

  ENDMETHOD.

ENDCLASS.
