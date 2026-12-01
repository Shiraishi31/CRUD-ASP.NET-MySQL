using System;
using System.Configuration;
using System.Data;
using MySql.Data.MySqlClient;

namespace CRUD.Pages
{
    public partial class CRUD : System.Web.UI.Page
    {
        // Conexión a MySQL. La cadena "conexion" se lee del Web.config (sección <connectionStrings>)
        readonly MySqlConnection con = new MySqlConnection(ConfigurationManager.ConnectionStrings["conexion"].ConnectionString);

        // id del usuario y operación (C, R, U, D) que llegan por la URL.
        // Se guardan en el ViewState para que no se pierdan al presionar un botón (PostBack)
        // y para que cada usuario tenga los suyos (una variable static se compartiría entre todos).
        string sID
        {
            get { return ViewState["sID"] == null ? "-1" : ViewState["sID"].ToString(); }
            set { ViewState["sID"] = value; }
        }

        string sOP
        {
            get { return ViewState["sOP"] == null ? "" : ViewState["sOP"].ToString(); }
            set { ViewState["sOP"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Obtener el id
            if (!Page.IsPostBack) // No se van a volver a ejecutar al presionar algún otro evento
            {
                if (Request.QueryString["id"] != null)
                {
                    sID = Request.QueryString["id"].ToString();

                    // Este método es el que carga los datos en los TextBox cuando se carga la página
                    CargarDatos();
                }

                if (Request.QueryString["op"] != null)
                {
                    sOP = Request.QueryString["op"].ToString();

                    switch (sOP)
                    {
                        case "C":
                            this.lblTitulo.Text = "Crear Usuario";
                            btnCreate.Visible = true;
                            break;
                        case "R":
                            this.lblTitulo.Text = "Consultar Usuario";
                            btnVolver.Visible = true;
                            DeshabilitarCampos();
                            break;
                        case "U":
                            this.lblTitulo.Text = "Modificar Usuario";
                            btnUpdate.Visible = true;
                            break;
                        case "D":
                            this.lblTitulo.Text = "Eliminar Usuario";
                            btnDelete.Visible = true;
                            DeshabilitarCampos();
                            break;
                    } // fin del switch
                } // fin del if
            }
        }

        // En Consulta y Eliminar los datos solo se muestran, no se editan
        void DeshabilitarCampos()
        {
            txtNombre.Enabled = false;
            txtEdad.Enabled = false;
            txtCorreo.Enabled = false;
            txtFechaNacimiento.Enabled = false;
        }

        // Trae los datos del usuario con sp_read y los coloca en los TextBox
        void CargarDatos()
        {
            int id;
            if (!int.TryParse(sID, out id))
            {
                Response.Redirect("Index.aspx");
                return;
            }

            con.Open();
            using (MySqlDataAdapter da = new MySqlDataAdapter("sp_read", con))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.Add("_idUsuario", MySqlDbType.Int32).Value = id;
                DataSet ds = new DataSet();
                ds.Clear();
                da.Fill(ds);
                con.Close();

                DataTable dt = ds.Tables[0];
                if (dt.Rows.Count == 0) // el id no existe
                {
                    Response.Redirect("Index.aspx");
                    return;
                }

                DataRow row = dt.Rows[0];
                txtNombre.Text = row["Nombre"].ToString();
                txtCorreo.Text = row["Correo"].ToString();
                txtEdad.Text = row["Edad"].ToString();

                // FechaNacimiento es el nombre de la columna en la base de datos
                DateTime d = Convert.ToDateTime(row["FechaNacimiento"]);
                txtFechaNacimiento.Text = d.ToString("yyyy-MM-dd"); // Formato que exige el control de fecha
            }
        } // Fin de CargarDatos

        // Revisa que no falte ningún dato antes de guardar
        bool DatosValidos()
        {
            int edad;
            DateTime fecha;

            if (txtNombre.Text.Trim() == "" || txtEdad.Text.Trim() == "" ||
                txtCorreo.Text.Trim() == "" || txtFechaNacimiento.Text.Trim() == "")
            {
                lblMensaje.Text = "Todos los campos son obligatorios.";
                return false;
            }
            if (!int.TryParse(txtEdad.Text, out edad) || edad < 0)
            {
                lblMensaje.Text = "La edad debe ser un número válido.";
                return false;
            }
            if (!DateTime.TryParse(txtFechaNacimiento.Text, out fecha))
            {
                lblMensaje.Text = "La fecha de nacimiento no es válida.";
                return false;
            }
            return true;
        }

        // Muestra un mensaje claro si MySQL rechaza la operación
        void MostrarError(MySqlException ex)
        {
            if (ex.Number == 1062) // clave duplicada: el correo es UNIQUE
                lblMensaje.Text = "Ya existe un usuario registrado con ese correo.";
            else
                lblMensaje.Text = "Error al guardar en la base de datos: " + ex.Message;
        }

        protected void btnCreate_Click(object sender, EventArgs e)
        {
            if (!DatosValidos()) return;

            try
            {
                using (MySqlCommand cmd = new MySqlCommand("insert_user", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    cmd.Parameters.Add("_nombre", MySqlDbType.VarChar).Value = txtNombre.Text.Trim();
                    cmd.Parameters.Add("_edad", MySqlDbType.Int32).Value = Convert.ToInt32(txtEdad.Text);
                    cmd.Parameters.Add("_correo", MySqlDbType.VarChar).Value = txtCorreo.Text.Trim();
                    cmd.Parameters.Add("_fechanacimiento", MySqlDbType.Date).Value = DateTime.Parse(txtFechaNacimiento.Text);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (MySqlException ex)
            {
                MostrarError(ex);
                return;
            }
            finally
            {
                con.Close();
            }

            Response.Redirect("Index.aspx");
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            if (!DatosValidos()) return;

            try
            {
                using (MySqlCommand cmd = new MySqlCommand("sp_update", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    cmd.Parameters.Add("_idUsuario", MySqlDbType.Int32).Value = Convert.ToInt32(sID); // Agregamos el parámetro _idUsuario
                    cmd.Parameters.Add("_nombre", MySqlDbType.VarChar).Value = txtNombre.Text.Trim();
                    cmd.Parameters.Add("_edad", MySqlDbType.Int32).Value = Convert.ToInt32(txtEdad.Text);
                    cmd.Parameters.Add("_correo", MySqlDbType.VarChar).Value = txtCorreo.Text.Trim();
                    cmd.Parameters.Add("_fechanacimiento", MySqlDbType.Date).Value = DateTime.Parse(txtFechaNacimiento.Text);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (MySqlException ex)
            {
                MostrarError(ex);
                return;
            }
            finally
            {
                con.Close();
            }

            Response.Redirect("Index.aspx");
        }

        // Eliminación lógica (sp_delete): marca el registro como anulado y guarda la fecha
        protected void btnDelete_Click(object sender, EventArgs e)
        {
            using (MySqlCommand cmd = new MySqlCommand("sp_delete", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("_idUsuario", MySqlDbType.Int32).Value = Convert.ToInt32(sID);

                con.Open();
                cmd.ExecuteNonQuery();
                con.Close();
            }
            Response.Redirect("Index.aspx");
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Index.aspx");
        }
    }
}
