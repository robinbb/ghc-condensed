{-# LANGUAGE Trustworthy #-}
module CheckB_Aux (
        trace
    ) where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))

import qualified Debug.Trace as D
import qualified Data.ByteString.Lazy.Char8 as BS

-- | Allowed declassification
trace :: String -> a -> a
trace s = D.trace $ s ++ show a3

a3 :: BS.ByteString
a3 = BS.take 3 $ BS.repeat 'a'

