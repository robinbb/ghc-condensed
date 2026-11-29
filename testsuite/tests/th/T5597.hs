{-# LANGUAGE TemplateHaskell #-}
module T5597 where
import Data.Int (Int)
import T5597a( f )

g = $(f [t| (Int, Int) |])
