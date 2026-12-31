{-# LANGUAGE TemplateHaskell #-}

import Prelude hiding (ifThenElse)
import T18102b_aux

x :: Int
x = $$(intQuote)

main :: IO ()
main = print x
