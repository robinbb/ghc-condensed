{-# LANGUAGE QuasiQuotes #-}
module T7918B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T7918A

ex1 = [qq|e1|]
ex2 = [qq|e2|]
ex3 = [qq|e3|]
ex4 = [qq|e4|]

tx1 = undefined :: [qq|t1|]
tx2 = undefined :: [qq|t2|]
tx3 = undefined :: [qq|t3|]
tx4 = undefined :: [qq|t4|]

px1 [qq|p1|] = undefined
px2 [qq|p2|] = undefined
px2 _ = error "px2: unexpected argument"
px3 [qq|p3|] = undefined
px4 [qq|p4|] = undefined
