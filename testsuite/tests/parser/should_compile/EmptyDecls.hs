module Main where {
import Prelude (Bool(False, True), print);

f x = x;
;
;
g y z = z;

main = print (g (f False) (f True));
}
