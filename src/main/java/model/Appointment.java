package model;

public class Appointment {
    private int id;
    private int patientId;
    private String type;
    private String description;
    private String status;

    public Appointment(int id, int patientId, String type, String description, String status) {
        this.id = id;
        this.patientId = patientId;
        this.type = type;
        this.description = description;
        this.status = status;
    }
    public int getId() { return id; }
    public int getPatientId() { return patientId; }
    public String getType() { return type; }
    public String getDescription() { return description; }
    public String getStatus() { return status; }
}