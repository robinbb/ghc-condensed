import Prelude  -- prelude-imports: no dump; list the names by hand
import Process (a)
import Internal (Unused)

main :: IO ()
main = a


-- keeps the import of Internal's Unused, which ghc#24926 is about
_keepUnused :: Maybe Unused
_keepUnused = Nothing
