<%@ Page Title="CRUD" Language="C#" MasterPageFile="~/MP.Master" AutoEventWireup="true" CodeBehind="CRUD.aspx.cs" Inherits="CRUD.Pages.CRUD" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="mx-auto text-center" style="width:300px">
        <asp:Label runat="server" CssClass="h2" ID="lblTitulo"></asp:Label>
    </div>
    <form runat="server" class="container mt-4" style="max-width: 500px;">
        <div class="mb-3">
            <label class="form-label">Nombre</label>
            <asp:TextBox runat="server" CssClass="form-control" ID="txtNombre" MaxLength="150"></asp:TextBox>
        </div>
        <div class="mb-3">
            <label class="form-label">Edad</label>
            <asp:TextBox runat="server" TextMode="Number" CssClass="form-control" ID="txtEdad"></asp:TextBox>
        </div>
        <div class="mb-3">
            <label class="form-label">Correo</label>
            <asp:TextBox runat="server" TextMode="Email" CssClass="form-control" ID="txtCorreo" MaxLength="150"></asp:TextBox>
        </div>
        <div class="mb-3">
            <label class="form-label">Fecha de Nacimiento</label>
            <asp:TextBox runat="server" TextMode="Date" CssClass="form-control" ID="txtFechaNacimiento"></asp:TextBox>
        </div>

        <asp:Label runat="server" ID="lblMensaje" CssClass="text-danger d-block mb-3" EnableViewState="false"></asp:Label>

        <%-- Los botones se activan dependiendo de la acción (op) que llega por la URL --%>
        <asp:Button runat="server" CssClass="btn btn-primary" ID="btnCreate" Text="Crear" Visible="false" OnClick="btnCreate_Click" />
        <asp:Button runat="server" CssClass="btn btn-warning" ID="btnUpdate" Text="Actualizar" Visible="false" OnClick="btnUpdate_Click" />
        <asp:Button runat="server" CssClass="btn btn-danger" ID="btnDelete" Text="Eliminar" Visible="false" OnClick="btnDelete_Click" />
        <asp:Button runat="server" CssClass="btn btn-dark" ID="btnVolver" Text="Volver" OnClick="btnVolver_Click" />
    </form>
</asp:Content>
