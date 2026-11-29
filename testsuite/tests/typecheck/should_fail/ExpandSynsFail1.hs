import Prelude  -- prelude-imports: no dump; list the names by hand
type Foo = Int
type Bar = Bool

main = print $ (1 :: Foo) == (False :: Bar)
