module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Criterion
import Criterion.Main

main :: IO ()
main = defaultMain
    [ env (return ()) $
       \ ~() -> bgroup "\"oops\"" [bench "dummy" $ nf id ()]
    , env (return ()) $
       \ ~() -> bgroup "'oops'" [bench "dummy" $ nf id ()]
    ]
