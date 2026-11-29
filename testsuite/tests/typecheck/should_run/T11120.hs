{-# LANGUAGE MagicHash #-}
-- See also TypeOf.hs

import Data.Function (($))
import System.IO (IO, print)
import GHC.Exts
import Data.Typeable

data CharHash = CharHash Char#

main :: IO ()
main = print $ typeRep (Proxy :: Proxy 'CharHash)
