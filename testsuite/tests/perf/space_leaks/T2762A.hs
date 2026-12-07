
module T2762A (input) where

import Data.Char (Char)
import Data.String (String)
import Prelude (error)

class InputOutput a where
    input :: String -> (a, String)

instance InputOutput Char where
    input (x : bs) = (x, bs)
    input _ = error "input: unexpected argument"

instance InputOutput a => InputOutput [a] where
    input ('0':bs) = ([], bs)
    input ('1':bs) = case input bs of
                     (x, bs') ->
                         case input bs' of
                         ~(xs, bs'') -> (x : xs, bs'')
    input _ = error "input: unexpected argument"
