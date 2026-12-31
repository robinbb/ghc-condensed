
import Prelude
import T23146_lifted_unliftedA

import Data.Type.Equality

fieldsSam :: NP True -> NP True -> Bool
fieldsSam (_ ::* xs) (_ ::* ys) = fieldsSam xs ys
fieldsSam (UNil Refl) (UNil Refl) = True
fieldsSam _ _ = error "fieldsSam: unexpected arguments"

main :: IO ()
main = print (fieldsSam (UNil Refl) (UNil Refl))


