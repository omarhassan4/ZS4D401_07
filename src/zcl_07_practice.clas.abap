CLASS zcl_07_practice DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_07_practice IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    CONSTANTS c_carrier_id TYPE /dmo/carrier_id VALUE 'LH'.

    TRY.
        DATA(carrier) = lcl_carrier=>get_instance( i_carrier_id = c_carrier_id ).
        out->write(
          EXPORTING
            data   = carrier->get_output(  )
            name   = 'Carrier Overview'
*          RECEIVING
*            output =
        ).
      CATCH zcx_07_failed INTO DATA(exc).
        out->write( exc->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
