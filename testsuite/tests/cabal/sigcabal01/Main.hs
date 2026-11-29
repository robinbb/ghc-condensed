import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified P.Lazy
import qualified P.Strict
main = P.Lazy.foo >> P.Strict.foo
