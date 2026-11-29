import Prelude  -- prelude-imports: no dump; list the names by hand
main = return ()
newtype Record a = Record { f :: a -> a }
class C a where f :: a -> a
