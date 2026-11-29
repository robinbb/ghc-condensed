{-# OPTIONS_GHC -fplugin DefaultInvalid #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
    op :: a -> ()

instance C Double where
    op x = ()

bar :: a -> ()
bar = op

main :: IO ()
main = pure ()
