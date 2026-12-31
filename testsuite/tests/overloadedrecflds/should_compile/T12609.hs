{-# OPTIONS_GHC -Werror #-}
module Main (main, T(MkT)) where

import Prelude

data T = MkT { _x :: Int }

main :: IO ()
main = return ()
