-- Test that a top-level definition with the same name as a record
-- field is rejected


import Prelude  -- prelude-imports: no dump; list the names by hand
foo = True

data T = MkT { foo :: Int }

main = print foo
