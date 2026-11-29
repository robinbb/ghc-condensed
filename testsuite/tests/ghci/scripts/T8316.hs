import Prelude  -- prelude-imports: no dump; list the names by hand
whnf :: a -> IO ()
whnf a = a `seq` (return ())

foo :: [Int]
foo = [1..]
