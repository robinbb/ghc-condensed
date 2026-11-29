
module T3811g where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: IO ()
f = do _ <- return ()
       _ <- return ()

