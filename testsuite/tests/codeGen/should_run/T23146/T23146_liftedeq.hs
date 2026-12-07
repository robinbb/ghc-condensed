import Data.Bool (Bool(True))
import System.IO (print)
import T23146_liftedeqA
import Prelude (error)

fieldsSam :: NP xs -> NP xs -> Bool
fieldsSam UNil UNil = True
fieldsSam _ _ = error "fieldsSam: unexpected arguments"
{-# OPAQUE fieldsSam #-}

main = print (fieldsSam UNil UNil)

