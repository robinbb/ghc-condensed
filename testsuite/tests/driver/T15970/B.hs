module B ( TypeClass(..) ) where

import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO)

import A

class Show a => TypeClass a where
    getSize :: a -> IO Int
    getSize a = toTypedData (show a)

    printA :: a -> IO ()
