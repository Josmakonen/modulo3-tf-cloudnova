variable "region" {
  description = "Región donde se va a desplegar" /*Aqui se define la region donde se va a trabajar, North Virginia*/
  type        = string
}

variable "bucket_name" {
  description = "Nombre del bucket S3 en aws" /*Este es el nombre del bucket donde se va almacenar la pagina*/
  type        = string
}