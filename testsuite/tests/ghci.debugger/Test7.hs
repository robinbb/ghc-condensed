import Prelude  -- prelude-imports: no dump; list the names by hand
import Control.Exception
main = evaluate (error "foo")
