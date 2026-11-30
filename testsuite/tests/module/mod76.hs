-- !!! Multiple modules per file
module M where
foo = 'a'

module N where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Prelude  -- prelude-imports: no dump; list the names by hand
bar = 'b'

