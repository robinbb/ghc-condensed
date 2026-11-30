module T3000S (sshow) where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

sshow :: Int -> String
sshow n =
    let nest  :: Int -> String
        nest 0 = " nest: " ++ hidden 0
        nest k = " nest: " ++ show k
    in
        " show: " ++ nest n

hidden :: Int -> String
hidden 1 = " hidden: 1"
hidden n = " hidden: " ++ show n
