module Bug where

import Prelude

pokeArray :: () -> ()
pokeArray = pokeArray

pokeSockAddr :: String -> () -> ()
pokeSockAddr path p = (case path of ('\0':_) -> pokeArray; _ -> error "pokeSockAddr: unexpected value") p
