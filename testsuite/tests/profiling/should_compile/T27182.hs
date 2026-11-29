module T27182 ( oneM ) where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

data Parser = BindP Int ( Char -> Bool )

oneM :: Int -> ( Char -> Bool ) -> Parser
oneM p = BindP p
