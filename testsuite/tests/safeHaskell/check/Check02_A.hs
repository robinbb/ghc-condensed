{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
module Check02_A (
        trace
    ) where

-- Prelude is Trustworthy; the Safe modules that also export these names
-- would add ghc-internal to the packages this module requires trusted.
import Prelude (fromInteger)

import Prelude ((++), ($), String, Show(show))

import qualified Debug.Trace as D
import qualified Data.ByteString.Lazy.Char8 as BS

-- | Allowed declassification
trace :: String -> a -> a
trace s = D.trace $ s ++ show a3

a3 :: BS.ByteString
a3 = BS.take 3 $ BS.repeat 'a'


