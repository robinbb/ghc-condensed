{-# LANGUAGE UnliftedNewtypes #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
main :: IO ()
main = return ()

newtype Baz = Baz (Show Int)
