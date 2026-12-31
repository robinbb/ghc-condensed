module Main(main) where

import Prelude

scoreWeek = scanr (:) [] $ repeat True

main = seq scoreWeek (putStrLn "good")

