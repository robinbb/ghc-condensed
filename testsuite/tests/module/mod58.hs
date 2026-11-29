-- !!! Multiple (identical) default decls
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
default (Int,Integer)
default (Int,Integer)
