
module Main( main ) where


import Prelude

main :: IO ()
main = seq (error "hello world!" :: Int) (return ())


