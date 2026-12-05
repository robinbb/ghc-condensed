
module T25901_exp_2 where

import Data.Int (Int)

import T25901_exp_2_helper (data m, data E, data f, data f2,
                            data v)

g :: Int -> ()
g x = let _e = E x x
          _ = f _e
          _ = f2 _e
          _ = m @Int
          _ = v
      in ()
