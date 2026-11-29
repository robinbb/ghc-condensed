-- !! signature bugs exposed by Sigbjorn Finne
--
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Flarp a = (b,b)

--More fun can be had if we change the signature slightly

type Bob a = a

type Flarp2 a = Bob (b,b)
