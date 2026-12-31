-- !!! ds016 -- case expressions
--
module ShouldCompile where

import Prelude

f x y z =
    case ( x ++ x ++ x ++ x ++ x ) of
        []      -> []
        [_]     -> error "2"
        [_,_,_] ->
                    case ( (y,z,y,z) ) of
--                    (True, _, False, _) | True == False -> z
--                    (True, _, False, _) | True == False -> z
                      _ -> z

        (_:_)  -> error "4"
