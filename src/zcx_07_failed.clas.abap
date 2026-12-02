CLASS zcx_07_failed DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

  DATA carrier_id TYPE /dmo/carrier_id READ-ONLY.

    INTERFACES if_t100_message .
    constants:
      begin of carrier_not_exist,
        msgid type symsgid value 'Z07_MEESAGES',
        msgno type symsgno value '010',
        attr1 type scx_attrname value 'carrier_id',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      end of carrier_not_exist.

      constants:
        begin of carrier_no_read_auth,
          msgid type symsgid value 'Z07_MEESAGES',
          msgno type symsgno value '020',
          attr1 type scx_attrname value 'carrier_id',
          attr2 TYPE scx_attrname VALUE '',
          attr3 TYPE scx_attrname VALUE '',
          attr4 TYPE scx_attrname VALUE '',
        end of carrier_no_read_auth.
    INTERFACES if_t100_dyn_msg .


METHODS constructor
  IMPORTING
    textid LIKE if_t100_message=>t100key OPTIONAL
    previous LIKE previous OPTIONAL
    carrier_id TYPE /DMO/CARRIER_ID OPTIONAL.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcx_07_failed IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).
    IF carrier_id IS NOT INITIAL.
    me->carrier_id = carrier_id.
    ENDIF.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
