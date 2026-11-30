module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.DocTest

main :: IO ()
main =
    doctest
        [ "-XOverloadedStrings"
        , "Network/HTTP/Types.hs"
        ]
