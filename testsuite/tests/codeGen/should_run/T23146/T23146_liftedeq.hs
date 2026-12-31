import Prelude
import T23146_liftedeqA

fieldsSam :: NP xs -> NP xs -> Bool
fieldsSam UNil UNil = True
fieldsSam _ _ = error "fieldsSam: unexpected arguments"
{-# OPAQUE fieldsSam #-}

main = print (fieldsSam UNil UNil)

