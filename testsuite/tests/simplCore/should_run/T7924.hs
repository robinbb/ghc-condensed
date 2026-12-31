module Main where
import Prelude
import Control.Exception (throwIO, Exception)
import Control.Monad (when)
import qualified Data.List.NonEmpty as NE

data Boom = Boom deriving (Show)
instance Exception Boom

main = do
    args <- return []

    -- Should throw this exception.
    when (length args /= 1) (throwIO Boom)

    -- With -O, instead throws this one from head [].
    let n = read (maybe (error "head: empty list") NE.head (NE.nonEmpty args))
    print (n :: Int)

    return ()